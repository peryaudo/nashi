#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The integrity and registry stores keep only findings with matching inputs."""
import contextlib
import importlib.machinery
import importlib.util
import io
import json
import os
from pathlib import Path
import subprocess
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


class EntryPoints(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.top = Path(temp.name)
        self.cache = self.top / "cache"
        self.root = self.top / "first"
        self.root.mkdir()
        patch = mock.patch.dict(os.environ, {"XDG_CACHE_HOME": str(self.cache), "LC_ALL": "C"})
        patch.start()
        self.addCleanup(patch.stop)
        toolchain = self.top / "toolchain"
        self.bin = toolchain / "bin"
        self.bin.mkdir(parents=True)
        for name in ("swift", "swiftc", "swift-frontend"):
            path = self.bin / name
            path.write_text(name)
            path.chmod(0o755)
        host = toolchain / "lib/swift/host"
        host.mkdir(parents=True)
        for name in ("libSwiftSyntax.so", "libSwiftParser.so"):
            (host / name).write_text(name)
        self.environment = {"PATH": str(self.bin)}

    def write(self, name, text):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def git(self, *args, root=None):
        env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
        return subprocess.run(["git", "-c", "core.hooksPath=/dev/null", "-c", "user.name=Fixture",
                               "-c", "user.email=fixture@example.org", *args],
                              cwd=root or self.root, env=env, check=True, capture_output=True, text=True).stdout

    def commit(self, *paths):
        self.git("init", "-q", "-b", "main")
        self.git("add", "--", *paths)
        self.git("commit", "-qm", "Fixture", "--", *paths)

    def versions(self, tool):
        return set((self.cache / "nashi" / tool).glob("*.entries"))

    def outcome(self, entry, args, stderr=False):
        output = io.StringIO()
        redirect = contextlib.redirect_stderr if stderr else contextlib.redirect_stdout
        with redirect(output):
            status = entry(args)
        return status, output.getvalue().splitlines()

    def test_integrity_command_reuses_a_store_across_worktrees_and_bypasses_it_on_request(self):
        swift = "Sources/Kit/Widget.swift"
        memo = "docs/spec/Widget.md"
        target = "tools/swift-decls/Sources/SwiftDeclsCore/Fixture.swift"
        inputs = ("Package.swift", "toolchain/SWIFT_VERSION", "harness/env.sh", target)
        for path in inputs:
            self.write(path, "// Fixture\n")
        self.write(swift, "struct Widget {}\n")
        self.write(memo, "# Ended the process\n\nWrong.swift\n")
        self.commit(swift, memo, *inputs)
        checkout = self.top / "second"
        self.git("worktree", "add", "--detach", str(checkout), "HEAD")

        def decls(root, paths):
            self.assertEqual(paths, [swift])
            return {swift: dict(path=swift, declarations=[], comments=[], inheritance=[],
                                stubs=[], unremovedAppleLanguages=[])}

        # Keep the entry point, repository check, Swift-report and memo paths real.
        other_checks = ("check_prompt", "check_images", "check_settings", "check_no_javascript",
                        "check_public_symbols", "check_new_direct_symbols", "check_backlog",
                        "check_cache_lifetime", "check_run_loop_clock", "check_old_rule_files",
                        "check_checkout_loads", "check_probe_process_state", "check_private_apps",
                        "check_flaky_tests")
        with contextlib.ExitStack() as stack:
            for name in other_checks:
                stack.enter_context(mock.patch.object(integrity, name))
            runner = stack.enter_context(mock.patch.object(integrity.unittest.TextTestRunner, "run"))
            runner.return_value.testsRun, runner.return_value.skipped = 1, []
            stack.enter_context(mock.patch.object(integrity, "ROOT", self.root))
            stack.enter_context(mock.patch.object(integrity, "swift_decls_environment", return_value=self.environment))
            fresh = stack.enter_context(mock.patch.object(integrity, "swift_decls", side_effect=decls))
            opened = stack.enter_context(mock.patch.object(lint_store, "Store", wraps=lint_store.Store))

            def run(args, reads, opens):
                fresh.reset_mock()
                opened.reset_mock()
                result = self.outcome(integrity.main, args)
                self.assertEqual((fresh.call_count, opened.call_count), (reads, opens))
                return result

            expected = (1, [
                f"lint-integrity: {swift}: missing SPDX-License-Identifier: Apache-2.0 header",
                f"lint-integrity: {memo}:3: names Wrong.swift as the source file of a crash; "
                "a memo says that the process ended, the precondition and the probes that bound it (§2.1.3)",
            ])
            self.assertEqual(run(["--no-store"], 1, 0), expected)
            self.assertEqual(self.versions("lint-integrity"), set())
            self.assertEqual(run([], 1, 1), expected)
            version, = self.versions("lint-integrity")
            with mock.patch.object(integrity, "ROOT", checkout):
                self.assertEqual(run([], 0, 1), expected)
                self.assertEqual(self.versions("lint-integrity"), {version})
                self.assertEqual(run(["--no-store"], 1, 0), expected)
            version.write_bytes(b"damaged")
            self.assertEqual(run([], 1, 1), expected)
            self.write(target, "// Changed target input\n")
            self.assertEqual(run([], 1, 1), expected)
            self.assertEqual(len(self.versions("lint-integrity")), 2)
            self.environment["SWIFTPM_TEST_SETTING"] = "changed"
            self.assertEqual(run([], 1, 1), expected)
            self.assertEqual(len(self.versions("lint-integrity")), 3)

    def test_registry_command_uses_current_compiler_version_and_bypasses_the_store(self):
        prefix = registry.TREES[0][0] + "/Kit/Widgets/"
        public = [prefix + name + ".swift" for name in ("first", "second")]
        for path in public:
            self.write(path, "struct Widget {}\n")
        for tree, _ in registry.TREES:
            (self.root / tree).mkdir(parents=True, exist_ok=True)
        self.commit(*public)
        executable = str(self.bin / "swiftc")

        def compiler(args, paths, extra=b""):
            with mock.patch.object(registry, "compiler_path", return_value=real_path):
                return original_compiler(args, paths, extra)

        real_path, original_compiler = registry.compiler_path(), registry.compiler
        with mock.patch.object(registry, "compiler_path", return_value=executable), \
                mock.patch.object(registry, "compiler", side_effect=compiler) as fresh, \
                mock.patch.object(registry, "compiler_imports", wraps=registry.compiler_imports) as imports, \
                mock.patch.object(lint_store, "Store", wraps=lint_store.Store) as opened:
            def run(flags, reads, opens):
                fresh.reset_mock()
                opened.reset_mock()
                imports.reset_mock()
                result = self.outcome(registry.run, ["--root", str(self.root), "--check", *flags], stderr=True)
                self.assertEqual((fresh.call_count, opened.call_count, imports.call_count), (reads, opens, opens))
                return result

            expected = (1, ["gen-registry: Kit/Widgets: conflicting top-level name 'Widget' "
                            "in Kit/Widgets/first and Kit/Widgets/second"])
            self.assertEqual(run(["--no-store"], 1, 0), expected)
            self.assertEqual(self.versions("gen-registry"), set())
            self.assertEqual(run([], 1, 1), expected)
            version, = self.versions("gen-registry")
            self.assertEqual(run([], 0, 1), expected)
            self.assertEqual(run(["--no-store"], 1, 0), expected)
            version.write_bytes(b"damaged")
            self.assertEqual(run([], 1, 1), expected)
            (self.bin / "swift-frontend").write_text("Changed compiler")
            self.assertEqual(run([], 1, 1), expected)
            self.assertEqual(len(self.versions("gen-registry")), 2)
            with mock.patch.dict(os.environ, {"SWIFT_TEST_SETTING": "changed"}):
                self.assertEqual(run([], 1, 1), expected)
            self.assertEqual(len(self.versions("gen-registry")), 3)


if __name__ == "__main__":
    unittest.main()
