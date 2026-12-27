#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The integrity and registry stores keep only findings with matching inputs."""
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock

TOOLS = Path(__file__).resolve().parents[2] / "tools"
sys.path.insert(0, str(TOOLS))
import lint_store


def load(tool):
    loader = importlib.machinery.SourceFileLoader(tool, str(TOOLS / tool))
    spec = importlib.util.spec_from_loader(tool, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


integrity = load("lint-integrity")
registry = load("gen-registry")


def blob(source):
    return lint_store.blob_id(source, b"0" * 40)


class FindingsStore(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.store_dir = self.root / "store"
        self.version = "f" * 64

    def store(self):
        return lint_store.Store(self.store_dir, self.version)

    def write(self, path, data):
        file = self.root / path
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_bytes(data)
        return blob(data)

    def test_integrity_reopens_every_input_and_keys_extensions_by_the_whole_module(self):
        paths = ["Sources/Kit/Base.swift", "Sources/Kit/Extension.swift"]
        trusted = dict(zip(map(os.fsencode, paths), (
            self.write(paths[0], b"public struct Widget {}"),
            self.write(paths[1], b"public extension Widget { func update() {} }"),
        )))

        def decls(root, batch):
            self.assertEqual(root, self.root)
            self.assertEqual(batch, paths)
            visible = (self.root / paths[0]).read_bytes().startswith(b"public ")
            return {path: dict(path=path, declarations=[{"name": "Widget.update()"}] if visible else [],
                               comments=[], inheritance=[], stubs=[], unremovedAppleLanguages=[]) for path in batch}

        with mock.patch.object(integrity, "swift_decls", side_effect=decls) as fresh:
            cold = integrity.Findings(self.root, self.store(), trusted)
            expected = cold.swift_reports(paths)
            fresh.assert_called_once_with(self.root, paths)
            self.assertEqual(expected[paths[1]]["declarations"], [{"name": "Widget.update()"}])
            cold.store.save(cold.current)

            fresh.reset_mock()
            warm = integrity.Findings(self.root, self.store(), trusted)
            self.assertEqual(warm.swift_reports(paths), expected)
            fresh.assert_not_called()

            changed = self.write(paths[0], b"struct Widget {}")
            self.assertEqual(warm.swift_reports(paths)[paths[1]]["declarations"], [])
            fresh.assert_called_once_with(self.root, paths)
            fresh.reset_mock()

            updated = integrity.Findings(self.root, self.store(), trusted.copy())
            updated.trusted[os.fsencode(paths[0])] = changed
            self.assertEqual(updated.swift_reports(paths)[paths[1]]["declarations"], [])
            fresh.assert_called_once_with(self.root, paths)
            fresh.reset_mock()

            (self.root / paths[0]).unlink()
            self.assertRaises(FileNotFoundError, warm.swift_reports, paths)
            fresh.assert_called_once_with(self.root, paths)

    def test_memo_diagnostics_are_equal_on_a_hit_and_current_on_changed_text(self):
        path = "docs/spec/Widget.md"
        text = "# Ended the process\n\nWrong.swift\n"
        trusted = {os.fsencode(path): self.write(path, text.encode())}
        cold = integrity.Findings(self.root, self.store(), trusted)
        expected = integrity.memo_findings(text)
        self.assertEqual(expected, [(3, "names Wrong.swift as the source file of a crash")])
        self.assertEqual(cold.memo(path, text), expected)
        cold.store.save(cold.current)
        warm = integrity.Findings(self.root, self.store(), trusted)
        with mock.patch.object(integrity, "memo_findings", wraps=integrity.memo_findings) as fresh:
            self.assertEqual(warm.memo(path, text), [list(row) for row in expected])
            fresh.assert_not_called()
            updated = "# Behavior\n\nThe process ended.\n"
            self.assertEqual(warm.memo(path, updated), [])
            fresh.assert_called_once_with(updated)

    def test_registry_reuses_only_public_matches_and_rejects_a_damaged_entry(self):
        data = b"struct Widget {}"
        path = "conformance/probes/Kit/Widgets/shape.swift"
        key = blob(data)
        store = self.store()
        facts = [["Widget", "struct_decl", 0, 15]]
        store.put_payload(key, json.dumps(facts).encode())
        store.save({key})
        store = self.store()
        trusted = {os.fsencode(path): key}
        probe = registry.Probe("Kit/Widgets/shape", path, False)
        probe.source = data
        self.assertEqual(registry.cached_parse_inputs([probe], (store, trusted, None)), ([], {key}, []))
        self.assertEqual(probe.declarations, facts)

        for source, index, private in ((b"struct Other {}", trusted, False), (data, {}, False), (data, trusted, True)):
            with self.subTest(source=source, trusted=bool(index), private=private):
                probe = registry.Probe("Kit/Widgets/shape", path, private)
                probe.source = source
                self.assertEqual(registry.cached_parse_inputs([probe], (store, index, None)), ([probe], set(), []))
                self.assertFalse(hasattr(probe, "declarations"))

        store.lines[key] = b"wrong " + store.lines[key].partition(b" ")[2]
        probe = registry.Probe("Kit/Widgets/shape", path, False)
        probe.source = data
        self.assertEqual(registry.cached_parse_inputs([probe], (store, trusted, None)),
                         ([probe], {key}, [(probe, key, key)]))

    def test_registry_conditional_facts_follow_the_import_search_identity(self):
        path = "conformance/probes/Kit/Widgets/shape.swift"
        data = b"#if canImport(WidgetKit)\nstruct Widget {}\n#endif"
        probe = registry.Probe("Kit/Widgets/shape", path, False)
        probe.source = data
        trusted = {os.fsencode(path): blob(data)}
        store = self.store()
        pending, keys, missed = registry.cached_parse_inputs([probe], (store, trusted, b"first"))
        self.assertEqual(pending, [probe])
        key, = keys
        self.assertEqual(missed, [(probe, blob(data), key)])
        store.put_payload(key, b"[]")
        store.save(keys)
        store = self.store()
        self.assertEqual(registry.cached_parse_inputs([probe], (store, trusted, b"first")), ([], keys, []))
        pending, new_keys, missed = registry.cached_parse_inputs([probe], (store, trusted, b"second"))
        self.assertEqual(pending, [probe])
        self.assertEqual(len(new_keys), 1)
        self.assertTrue(new_keys.isdisjoint(keys))
        self.assertEqual(missed, [(probe, blob(data), next(iter(new_keys)))])
        self.assertEqual(registry.cached_parse_inputs([probe], (store, trusted, None)), ([probe], set(), []))

    def test_registry_rechecks_cross_file_conflicts_with_one_cached_input(self):
        paths = ["conformance/probes/Kit/Widgets/" + name + ".swift" for name in ("other", "shape")]
        trusted = dict(zip(map(os.fsencode, paths), (
            self.write(paths[0], b"struct Other {}\n"),
            self.write(paths[1], b"struct Widget {}\n"),
        )))

        def probes():
            result = []
            for name, path in zip(("other", "shape"), paths):
                probe = registry.Probe("Kit/Widgets/" + name, path, False)
                errors, stamps = [], []
                probe.source = registry.check_source(self.root, probe, errors, stamps)
                self.assertEqual(errors, [])
                probe.stamp, = stamps
                result.append(probe)
            return result

        self.assertEqual(registry.declaration_errors(self.root, probes(), (self.store(), trusted, None)), [])
        with mock.patch.object(registry, "parse_batch", wraps=registry.parse_batch) as fresh:
            self.assertEqual(registry.declaration_errors(self.root, probes(), (self.store(), trusted, None)), [])
            fresh.assert_not_called()
            self.write(paths[0], b"struct Widget { let changed = 1 }\n")
            changed = probes()
            errors = registry.declaration_errors(self.root, changed, (self.store(), trusted, None))
            fresh.assert_called_once_with([changed[0]])
        self.assertEqual(errors, registry.declaration_errors(self.root, probes()))
        self.assertEqual(errors, ["Kit/Widgets: conflicting top-level name 'Widget' in Kit/Widgets/other and Kit/Widgets/shape"])

    def test_duplicate_keys_are_misses(self):
        key = b"known"
        store = self.store()
        store.put_payload(key, b"first")
        store.save({key})
        line = self.store().lines[key]
        with open(store.path, "ab") as entries:
            entries.write(line + b"\n")
        self.assertIsNone(self.store().payload(key))


if __name__ == "__main__":
    unittest.main()
