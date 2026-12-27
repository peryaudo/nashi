#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The assets of a private app's scenario (oracle/README.md, "Assets"), with an invented app and
invented files. ffmpeg and ffprobe are stand-ins here, so that no test needs them installed."""
import importlib.machinery
import importlib.util
import io
import json
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import sys
import tarfile
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from unittest.mock import patch

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "harness"))
sys.path.insert(0, str(ROOT / "harness/tests"))
sys.path.insert(0, str(ROOT / "oracle/OracleHost"))
import aac_library
import app_scenario
from hang_limit import HANG_LIMIT
import scenario_assets
from test_oracle_app_scenario import private_app_of
from test_oracle_app_tree import load, snapshot_node

PLACE = "Art/Sealed"
# Invented names, long enough for harness/private_text.py to know them.
NAMES = ("copper_weathervane.dat", "drifting_lantern_song.m4a", "teapot_chorus.aac")


def git(where, *args):
    env = {k: v for k, v in os.environ.items() if not k.startswith(("GIT_", "NASHI_"))}
    env.update(GIT_CONFIG_GLOBAL=os.devnull, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid",
               GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@example.invalid")
    return subprocess.run(["git", "-C", str(where), *args], env=env, check=True, capture_output=True,
                          text=True).stdout


class Own:
    """apps/own below `root`: a clone that ignores Art/, a scenario "night" and a directory of
    invented files outside `root`."""

    def __init__(self, base, *, assets=True):
        self.root, self.files = base / "root", base / "files"
        self.root.mkdir()
        app, report = private_app_of(self.root)
        self.app, self.source = app, app / "src"
        self.records = app / "private/scenarios/night"
        self.records.mkdir(parents=True)
        for name in ("scenario.json", "fixtures", "recorded-trees.json"):
            (app / "private" / name).rename(self.records / name)
        self.report = report
        git(self.source, "init", "-q")
        (self.source / ".gitignore").write_text("Art/\n")
        (self.source / "App.swift").write_text("// invented\n")
        git(self.source, "add", ".")
        git(self.source, "commit", "-qm", "base")
        (self.files / "deep").mkdir(parents=True)
        (self.files / NAMES[0]).write_bytes(b"copper")
        (self.files / "deep" / "second_weathervane.dat").write_bytes(b"tin")
        (self.files / ".hidden").write_bytes(b"not laid in")
        if assets:
            self.declare()

    def declare(self, directory=None, at=PLACE, text=None):
        document = {"version": 1, "directory": str(directory or self.files), "at": at}
        (self.records / "assets.json").write_text(json.dumps(document) if text is None else text)

    def load(self):
        return scenario_assets.load(self.records, self.source, self.root)

    def record(self, digest):
        report = dict(self.report)
        if digest is not None:
            report["assets_sha256"] = digest
        (self.records / "recorded-trees.json").write_text(json.dumps(report))


class Base(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory(prefix="nashi-assets-")
        self.addCleanup(temporary.cleanup)
        self.base = Path(temporary.name).resolve()


class DeclarationTests(Base):
    def setUp(self):
        super().setUp()
        self.own = Own(self.base)

    def refuses(self, message):
        with self.assertRaises(scenario_assets.Refused) as refused:
            self.own.load()
        self.assertIn(message, str(refused.exception))
        for name in (*NAMES, "weathervane", "Sealed", "App.swift"):
            self.assertNotIn(name, str(refused.exception))

    def test_a_valid_declaration_holds_the_shown_files_and_a_scenario_without_one_has_none(self):
        assets = self.own.load()
        self.assertEqual(assets.files, [NAMES[0], "deep/second_weathervane.dat"])
        (self.own.records / "assets.json").unlink()
        self.assertIsNone(self.own.load())

    def test_the_digest_holds_names_contents_and_place_and_no_hidden_file(self):
        seen = [self.own.load().digest]
        (self.own.files / ".hidden").write_bytes(b"other")
        self.assertEqual(self.own.load().digest, seen[0])
        for change in (lambda: (self.own.files / NAMES[0]).write_bytes(b"silver"),
                       lambda: (self.own.files / NAMES[0]).rename(self.own.files / "renamed.dat"),
                       lambda: (self.own.files / "empty").mkdir(),
                       lambda: self.own.declare(at="Art/Other")):
            change()
            seen.append(self.own.load().digest)
        self.assertEqual(len(set(seen)), len(seen), seen)

    def test_a_malformed_declaration_is_refused(self):
        good = {"version": 1, "directory": str(self.own.files), "at": PLACE}
        for text, message in (("{", "not a JSON document"), ("[]", "must be"),
                              (json.dumps(dict(good, version=2)), "must be"),
                              (json.dumps(dict(good, extra=1)), "must be"),
                              (json.dumps(dict(good, at=3)), "must be"),
                              ('{"version":1,"version":1,"directory":"/x","at":"Art"}', "not a JSON document"),
                              (json.dumps(dict(good, directory="files")), "absolute path")):
            with self.subTest(text=text):
                self.own.declare(text=text)
                self.refuses(message)
        (self.own.records / "assets.json").unlink()
        (self.own.records / "assets.json").mkdir()
        self.refuses("not a regular file")

    def test_a_place_outside_the_source_or_reserved_is_refused(self):
        for at in ("", "/Art", "../Art", "Art/../x", "./Art", "Art//x", "Art/.git", "Art/.BUILD"):
            with self.subTest(at=at):
                self.own.declare(at=at)
                self.refuses("must be a relative path")

    def test_a_directory_inside_around_or_instead_of_the_repository_is_refused(self):
        inside = self.own.root / "inside"
        inside.mkdir()
        (inside / "file").write_text("x")
        for directory in (inside, self.base):
            with self.subTest(directory=directory):
                self.own.declare(directory)
                self.refuses("outside the repository")
        link = self.base / "link"
        link.symlink_to(self.own.files)
        for directory, message in ((link, "is not a directory"), (self.own.files / NAMES[0], "is not a directory"),
                                   (self.base / "absent", "cannot be read")):
            with self.subTest(directory=directory):
                self.own.declare(directory)
                with self.assertRaisesRegex(scenario_assets.Refused, message):
                    self.own.load()

    def test_the_root_checkout_of_a_worktree_is_part_of_the_repository(self):
        git(self.own.root, "init", "-q", "-b", "main")
        git(self.own.root, "commit", "-qm", "base", "--allow-empty")
        worktree = self.base / "elsewhere"
        git(self.own.root, "worktree", "add", "-q", "-b", "item", str(worktree))
        beside = self.own.root / "beside"
        beside.mkdir()
        with self.assertRaisesRegex(scenario_assets.Refused, "outside the repository"):
            scenario_assets.outside(beside, "assets.json", worktree)

    def test_the_place_must_be_ignored_by_the_apps_own_gitignore(self):
        ignore = self.own.source / ".gitignore"
        for text in ("Other/\n", "Art/*\n!Art/Sealed\n"):
            with self.subTest(text=text):
                ignore.write_text(text)
                self.refuses("not ignored by the app's own .gitignore")
        ignore.write_text("Other/\n")
        (self.own.source / ".git/info/exclude").write_text("Art/\n")
        self.refuses("not ignored by the app's own .gitignore")

    def test_the_place_must_be_absent_from_the_clone(self):
        (self.own.source / "Art").mkdir()
        self.own.load()  # A parent that is there is no obstacle.
        (self.own.source / PLACE).mkdir()
        self.refuses("must be absent")
        (self.own.source / PLACE).rmdir()
        (self.own.source / "Art").rmdir()
        (self.own.source / "art").mkdir()
        self.refuses("differs only in case")
        (self.own.source / "art").rmdir()
        (self.own.source / "Art").symlink_to(self.base)
        self.refuses("not a directory")
        (self.own.source / "Art").unlink()
        shutil.rmtree(self.own.source / ".git")
        self.refuses("not a git clone")

    def test_only_directories_and_regular_files_are_taken(self):
        (self.own.files / "a_link").symlink_to(self.own.files / NAMES[0])
        os.mkfifo(self.own.files / ".a_fifo")
        self.refuses("holds 2 entries that are neither files nor directories")

    def test_an_empty_directory_and_names_that_differ_only_in_case_are_refused(self):
        (self.own.files / NAMES[0].upper()).write_bytes(b"x")
        self.refuses("differ only in case")
        empty = self.base / "empty"
        (empty / "nothing").mkdir(parents=True)
        self.own.declare(empty)
        self.refuses("holds no file")

    def test_a_file_over_the_limit_is_refused(self):
        with patch.object(scenario_assets, "MAX_FILE", 5):
            self.refuses("larger than 5 bytes")
        with patch.object(scenario_assets, "MAX_TOTAL", 8):
            self.refuses("larger than 8 bytes together")

    def test_320_files_of_more_than_16_MiB_together_are_taken(self):
        for number in range(320):
            (self.own.files / f"piece{number}").write_bytes(bytes([number % 251]) * 60000)
        self.assertEqual(len(self.own.load().files), 322)


FFPROBE = r'''#!/usr/bin/env python3
import json, sys
data = open(sys.argv[-1].removeprefix("file:"), "rb").read()
streams = [{"codec_type": "audio", "codec_name": "alac" if b"alac" in data else "aac"}]
if b"film" in data:
    streams.append({"codec_type": "video", "codec_name": "h264", "disposition": {"attached_pic": 0}})
if b"cover" in data:
    streams.append({"codec_type": "video", "codec_name": "png", "disposition": {"attached_pic": 1}})
sys.exit(1) if b"broken" in data else print(json.dumps({"streams": streams}))
'''
FFMPEG = r'''#!/usr/bin/env python3
import sys
source = sys.argv[sys.argv.index("-i") + 1].removeprefix("file:")
assert sys.argv[sys.argv.index("-c:a") + 1] == "pcm_s16le"
data = open(source, "rb").read()
sys.exit(1) if b"refused" in data else open(sys.argv[-1].removeprefix("file:"), "wb").write(b"RIFF" + data)
'''
M4A, ADTS = b"\0\0\0\x20ftypM4A ", b"\xff\xf1\x50\x80"


class ConversionTests(Base):
    def setUp(self):
        super().setUp()
        self.tools = self.base / "tools"
        self.tools.mkdir()
        for name, text in (("ffmpeg", FFMPEG), ("ffprobe", FFPROBE)):
            (self.tools / name).write_text(text)
            (self.tools / name).chmod(0o755)
        self.path = f"{self.tools}{os.pathsep}{os.environ['PATH']}"

    def files(self, **contents):
        written = []
        for name, data in contents.items():
            (self.base / name).write_bytes(data)
            written.append(self.base / name)
        return written

    def test_each_aac_sound_becomes_wav_under_its_name_and_nothing_else_changes(self):
        sounds = {"a": M4A + b"one", "b": ADTS + b"two", "c": M4A + b"cover",
                  "d": b"ID3\4\0\0\0\0\0\1x" + ADTS}
        others = {"e": M4A + b"alac", "f": M4A + b"film", "g": b"ID3\4\0\0\0\0\0\1x\xff\xfb\x90\0", "h": b"{}"}
        paths = self.files(**sounds, **others)
        with patch.dict(os.environ, PATH=self.path):
            self.assertEqual(scenario_assets.convert_sounds(paths), 4)
        self.assertEqual({p.name: p.read_bytes() for p in paths},
                         dict({name: b"RIFF" + data for name, data in sounds.items()}, **others))
        self.assertEqual(sorted(p.name for p in self.base.iterdir() if p.is_file()), sorted([*sounds, *others]))

    def test_a_picture_in_an_ftyp_box_is_laid_in_unchanged_and_needs_no_tool(self):
        brands = (b"heic", b"heix", b"mif1", b"msf1", b"avif", b"avis")
        pictures = {brand.decode(): b"\0\0\0\x18ftyp" + brand + b"\0\0\0\0mif1 broken" for brand in brands}
        paths = self.files(**pictures)
        # Neither without the tools nor with tools that fail on such a file.
        for path in (str(self.base / "none"), self.path):
            with patch.dict(os.environ, PATH=path):
                self.assertEqual(scenario_assets.convert_sounds(paths), 0)
        self.assertEqual({p.name: p.read_bytes() for p in paths}, pictures)

    def test_without_ffmpeg_a_sound_fails_and_other_files_need_none(self):
        with patch.dict(os.environ, PATH=str(self.base / "none")):
            self.assertEqual(scenario_assets.convert_sounds(self.files(plain=b"text")), 0)
            with self.assertRaisesRegex(scenario_assets.Refused, "2 files .* needs ffmpeg and ffprobe"):
                scenario_assets.convert_sounds(self.files(a=M4A, b=ADTS))

    def test_a_tool_that_fails_is_a_refusal_without_the_files_name(self):
        for data, message in ((M4A + b"broken", "ffprobe failed"), (M4A + b"refused", "ffmpeg failed")):
            with self.subTest(message=message), patch.dict(os.environ, PATH=self.path), \
                    self.assertRaisesRegex(scenario_assets.Refused, message) as refused:
                scenario_assets.convert_sounds(self.files(secret_name=data))
            self.assertNotIn("secret_name", str(refused.exception))


def runner_of(own, nashi):
    """main() of tools/app-scenario on the apps below own.root, with a stand-in for nashi."""
    runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
    replay = runner["replay"]

    def run(*arguments):
        with patch.dict(runner["main"].__globals__, {
                "APPS_ROOT": own.root,
                "replay": lambda *args, **kwargs: replay(*args, nashi=nashi, **kwargs)}), \
                patch.object(sys, "argv", ["app-scenario", "own", "--scenario", "night", *arguments]), \
                redirect_stdout(io.StringIO()) as out, redirect_stderr(io.StringIO()) as error:
            status = runner["main"]()
        return status, out.getvalue(), error.getvalue()

    return run


class ReplayTests(Base):
    def setUp(self):
        super().setUp()
        self.own = Own(self.base)
        self.built = self.base / "built"
        (self.base / "actual.json").write_text(json.dumps(self.own.report["steps"][0]["tree"]))
        self.nashi = self.base / "nashi"
        self.nashi.write_text(f"""#!/bin/sh
if [ $1 = build ]; then
  echo $2 >> '{self.built}'; cp $2/{PLACE}/{NAMES[0]} '{self.base}/seen' 2>/dev/null
  mkdir -p $2/.build; echo kept >> $2/.build/marker
fi
if [ $1 = tree ]; then cat '{self.base}/actual.json'; fi
if [ $1 = run ]; then
  id={'a' * 32}; mkdir -p .nashi/sessions/$id
  echo "Own: Bedtime Waltz" > .nashi/sessions/$id/output.log
  sleep {HANG_LIMIT} >/dev/null 2>&1 & echo $! > .nashi/sessions/$id/pid
  echo "{{\\"session\\": \\"$id\\"}}"
fi
""")
        self.nashi.chmod(0o755)
        self.run_scenario = runner_of(self.own, self.nashi)
        self.copy = self.own.root / ".build/app-assets/own/night/src"

    def test_a_replay_builds_a_copy_with_the_files_and_leaves_the_clone(self):
        self.own.record(self.own.load().digest)
        for _ in range(2):
            status, out, error = self.run_scenario()
            self.assertEqual((status, out), (0, "step 0: PASS\n"), error)
        self.assertEqual(self.built.read_text().split(), [str(self.copy)] * 2)
        self.assertEqual((self.base / "seen").read_bytes(), b"copper")
        self.assertEqual((self.copy / PLACE / "deep/second_weathervane.dat").read_bytes(), b"tin")
        self.assertFalse((self.copy / PLACE / ".hidden").exists())
        self.assertFalse((self.copy / ".git").exists())
        # What the build made in the copy stays for the next one.
        self.assertEqual((self.copy / ".build/marker").read_text(), "kept\nkept\n")
        self.assertFalse((self.own.source / "Art").exists())
        self.assertEqual(git(self.own.source, "status", "--porcelain", "--ignored"), "")

    def test_a_replay_with_other_files_is_refused_before_it_builds(self):
        digest = self.own.load().digest
        cases = [(digest, lambda: (self.own.files / NAMES[0]).write_bytes(b"silver")),
                 (None, lambda: None),
                 (digest, lambda: (self.own.records / "assets.json").unlink())]
        for recorded, change in cases:
            self.own.record(recorded)
            change()
            status, out, error = self.run_scenario()
            self.assertEqual((status, out), (1, ""))
            self.assertIn("was not made with", error)
        self.assertFalse(self.built.exists())

    def test_a_scenario_without_assets_is_replayed_from_the_clone(self):
        (self.own.records / "assets.json").unlink()
        self.own.record(None)
        status, _, error = self.run_scenario()
        self.assertEqual((status, self.built.read_text().split()), (0, [str(self.own.source)]), error)
        self.assertFalse((self.own.root / ".build").exists())

    def test_lay_out_keeps_aac_only_with_the_optional_decoder(self):
        sound = NAMES[0]
        original = M4A + b"test sound"
        (self.own.files / sound).write_bytes(original)

        def convert(paths):
            path = self.copy / PLACE / sound
            self.assertIn(path, paths)
            self.assertEqual(path.read_bytes(), original)
            path.write_bytes(b"RIFF" + original)
            return 1

        with patch.object(scenario_assets, "convert_sounds", side_effect=convert) as converter:
            with patch.object(aac_library, "discover", return_value=aac_library.Decoder({}, ["-DNASHI_HAVE_AAC"])):
                status, _, error = self.run_scenario("--lay-out")
                self.assertEqual(status, 0, error)
                self.assertEqual((self.copy / PLACE / sound).read_bytes(), original)
                converter.assert_not_called()
            with patch.object(aac_library, "discover", return_value=aac_library.Decoder({}, [])):
                status, _, error = self.run_scenario("--lay-out")
                self.assertEqual(status, 0, error)
                self.assertEqual((self.copy / PLACE / sound).read_bytes(), b"RIFF" + original)
                converter.assert_called_once()
        self.assertEqual((self.own.files / sound).read_bytes(), original)

    def test_lay_out_makes_the_copy_and_needs_no_recording(self):
        (self.own.records / "recorded-trees.json").unlink()
        status, out, error = self.run_scenario("--lay-out")
        self.assertEqual((status, out), (0, f"source: {self.copy}\nfixtures: {self.own.records / 'fixtures'}\n"), error)
        self.assertEqual((self.copy / PLACE / NAMES[0]).read_bytes(), b"copper")
        (self.own.records / "assets.json").unlink()
        status, _, error = self.run_scenario("--lay-out")
        self.assertEqual(status, 1)
        self.assertIn("takes a scenario that has assets.json", error)

    def test_assets_beside_no_named_scenario_are_refused(self):
        shutil.copy(self.own.records / "assets.json", self.own.app / "private/assets.json")
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        with self.assertRaisesRegex(scenario_assets.Refused, "only a named scenario"):
            runner["assets_of"](self.own.app, object(), None)

    def test_a_place_that_is_not_ignored_fails_the_replay_by_name_of_no_file(self):
        (self.own.source / ".gitignore").write_text("")
        status, _, error = self.run_scenario()
        self.assertEqual(status, 1)
        self.assertIn("not ignored", error)
        self.assertNotIn("Sealed", error)

    def test_nashi_takes_the_copy_for_the_apps_clone(self):
        loader = importlib.machinery.SourceFileLoader("nashi_under_test", str(ROOT / "nashi"))
        nashi = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        loader.exec_module(nashi)
        self.copy.mkdir(parents=True)
        found = [clone for clone in nashi.app_sources(self.own.root, "own")
                 if nashi.holds_project({"name": "own"}, clone, self.copy)]
        self.assertEqual(found, [self.copy])


class DaemonTests(Base):
    def setUp(self):
        super().setUp()
        self.own = Own(self.base)
        (self.own.source / "project.yml").write_text(
            "name: Own\ntargets:\n  Own:\n    type: application\n    platform: iOS\n"
            "    deploymentTarget: \"18.0\"\n    sources:\n      - App.swift\n      - path: Art/Sealed\n        type: folder\n")
        manifest = json.loads((self.own.records / "scenario.json").read_text())
        manifest["project"] = "project.yml"
        (self.own.records / "scenario.json").write_text(json.dumps(manifest))
        (self.own.records / "recorded-trees.json").unlink()
        self.daemon = load("assets_daemon", ROOT / "harness/oracle-daemon")

    def job(self, *, remove_status=0, mac=None):
        sent, commands = {}, []

        def snapshot(run, worktree, archive_path, synced):
            digests = {"oracle/ORACLE_ENV.json": "env"}
            with tarfile.open(archive_path, "w") as archive:
                for relative in synced:
                    path = self.own.root / relative
                    for found in ([path] if path.is_file() else sorted(path.rglob("*"))):
                        name = found.relative_to(self.own.root).as_posix()
                        if found.is_file() and "/.git/" not in name:
                            archive.add(found, arcname=name)
                            digests[name] = app_scenario.run.sha256(found.read_bytes())
            return digests

        def remote(script, stdin=None, **unused):
            commands.append(script)
            if mac is not None and script in (self.daemon.REMOTE_SEND, self.daemon.REMOTE_REMOVE):
                # The daemon's own shell commands, run in a directory that stands for the Mac's.
                data = None if stdin is None else stdin.read()
                subprocess.run(["sh", "-c", script], cwd=mac, input=data, check=True, timeout=HANG_LIMIT)
                if data is not None:
                    for found in (mac / "tree").rglob("*"):
                        sent[found.relative_to(mac / "tree").as_posix()] = found.read_bytes() if found.is_file() else None
                return 0, b"", ""
            if stdin is not None:
                with tarfile.open(fileobj=io.BytesIO(stdin.read())) as archive:
                    for member in archive.getmembers():
                        sent[member.name] = archive.extractfile(member).read() if member.isfile() else None
            if script == self.daemon.REMOTE_REMOVE:
                return remove_status, b"", "denied"
            if "app-scenario" not in script:
                return 0, b"", ""
            step = {"id": "hum-along", "waitHeldAtFirstReading": True, "tree": snapshot_node("UIWindow", []),
                    "logs": []}
            report = {"result": 1, "exit": 0, "ok": True, "schema": app_scenario.run.RESULT_SCHEMA,
                      "scenario_sha256": app_scenario.run.sha256(sent["apps/own/private/scenarios/night/scenario.json"]),
                      "oracle_env_sha256": "env", "unmatched_requests": [], "steps": [step]}
            return 0, json.dumps(report).encode(), ""

        with patch.object(self.daemon, "asking_worktree", return_value=str(self.own.root)), \
                patch.object(self.daemon, "snapshot", side_effect=snapshot), patch.object(self.daemon, "reached"), \
                patch.object(self.daemon, "remote_raw", side_effect=remote):
            result = self.daemon.job_app_scenario({"id": "t", "kind": "app-scenario", "probes": [], "app": "own",
                                                   "scenario": "night"})
        return result, sent, commands

    def test_the_tree_holds_the_files_and_the_project_read_from_it_and_is_removed(self):
        digest = self.own.load().digest
        result, sent, commands = self.job()
        self.assertEqual((result.get("ok"), result.get("assets_sha256")), (True, digest),
                         (self.own.records / "oracle-error.txt").read_text() if not result.get("ok") else "")
        self.assertEqual(sent[f"apps/own/src/{PLACE}/{NAMES[0]}"], b"copper")
        self.assertEqual(sent[f"apps/own/src/{PLACE}/deep/second_weathervane.dat"], b"tin")
        self.assertNotIn(f"apps/own/src/{PLACE}/.hidden", sent)
        project = sent["apps/own/src/NashiGenerated.xcodeproj/project.pbxproj"]
        self.assertIn(PLACE.encode(), project)
        self.assertEqual((self.own.app / "private/missing-files.txt").read_text(), "")
        self.assertEqual(commands[-1], self.daemon.REMOTE_REMOVE)
        self.assertEqual(json.loads((self.own.records / "recorded-trees.json").read_text())["assets_sha256"], digest)
        self.assertFalse((self.own.source / "Art").exists())
        self.assertNotIn("weathervane", json.dumps(result))

    def test_82_MB_in_320_files_are_replayed_and_sent_and_removed_on_the_other_side(self):
        for path in (self.own.files / NAMES[0], self.own.files / "deep/second_weathervane.dat"):
            path.unlink()
        pieces = {}
        for number in range(320):
            name = f"piece{number:03}.dat"
            pieces[name] = os.urandom(82_000_000 // 320)
            (self.own.files / "deep" / name).write_bytes(pieces[name])
        mac = self.base / "mac"
        (mac / "work/scenario").mkdir(parents=True)
        (mac / "work/scenario/left").write_text("of an earlier run")
        result, sent, commands = self.job(mac=mac)
        self.assertTrue(result["ok"], result)
        self.assertIn(" --assets", next(c for c in commands if "app-scenario --root" in c))
        self.assertEqual({name: sent[f"apps/own/src/{PLACE}/deep/{name}"] for name in pieces}, pieces)
        self.assertEqual(sorted(p.relative_to(mac).as_posix() for p in mac.rglob("*")), ["out", "work", "work/shots"])
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        with patch.dict(runner["main"].__globals__, {"APPS_ROOT": self.own.root}), \
                runner["laid_out"](self.own.app, "night", "", self.own.load()) as copy:
            self.assertEqual({name: (copy / PLACE / "deep" / name).read_bytes() for name in pieces}, pieces)

    def test_the_mac_removes_the_files_however_its_run_ends(self):
        mac, work = self.base / "tree", self.base / "work"
        arguments = ["--root", str(mac), "--work", str(work), "--app", "own", "--private"]

        def fail(*args, **kwargs):
            (work / "src").mkdir(parents=True, exist_ok=True)
            (work / "src/asset").write_text("x")
            raise app_scenario.run.Stop(4, "the build failed")

        for flag, kept in ((["--assets"], False), ([], True)):
            (mac / "apps/own/src").mkdir(parents=True, exist_ok=True)
            with self.subTest(flag=flag), patch.object(app_scenario, "execute", side_effect=fail), \
                    patch.object(app_scenario.run, "load_pin", return_value=({}, "env")), \
                    patch.object(app_scenario.run, "environment_differences", return_value=[]), \
                    redirect_stdout(io.StringIO()) as out:
                self.assertEqual(app_scenario.main(arguments + flag), 4)
            self.assertEqual(json.loads(out.getvalue())["error"], "the build failed")
            self.assertEqual(((mac / "apps/own/src").exists(), work.exists()), (kept, kept))

    def test_a_scenario_without_assets_is_sent_and_recorded_as_before(self):
        (self.own.records / "assets.json").unlink()
        result, sent, commands = self.job()
        self.assertTrue(result["ok"], result)
        self.assertNotIn("assets_sha256", result)
        self.assertNotIn(self.daemon.REMOTE_REMOVE, commands)
        self.assertEqual([name for name in sent if "Art" in name], [])

    def test_a_refusal_and_a_failed_removal_are_kept_private_and_record_nothing(self):
        for text, kwargs, said in ((None, {"remove_status": 1}, "removing the job's tree"),
                                   ("Other/\n", {}, "not ignored")):
            with self.subTest(said=said):
                if text:
                    (self.own.source / ".gitignore").write_text(text)
                result, sent, _ = self.job(**kwargs)
                self.assertEqual((result["ok"], result["error"]), (False,
                                 "the scenario of a private app failed; "
                                 "why is in apps/own/private/scenarios/night/oracle-error.txt"))
                self.assertIn(said, (self.own.records / "oracle-error.txt").read_text())
                self.assertFalse((self.own.records / "recorded-trees.json").exists())
        self.assertEqual(sent, {})


class RecordingStepTests(Base):
    def setUp(self):
        super().setUp()
        self.own = Own(self.base)
        self.module = runpy.run_path(str(ROOT / "harness/app-recording"))
        self.scope = self.module["record_private"].__globals__
        self.asked = []
        previous = os.getcwd()
        self.addCleanup(os.chdir, previous)
        os.chdir(self.own.root)
        (self.own.records / "recorded-trees.json").unlink()

    def record(self):
        def ask(app, name, directory, checkout, assets=None):
            self.asked.append(assets)
            (directory / "recorded-trees.json").write_text(json.dumps({"assets_sha256": assets}))
            return {"steps": 1}

        with patch.dict(self.scope, {"named_scenarios": lambda item: ["night"], "ask_private": ask}):
            return self.module["record_private"]("Own/Night", [])

    def test_changed_files_are_recorded_again_and_a_scenario_without_assets_keeps_its_recording(self):
        self.record()
        self.record()
        (self.own.files / NAMES[0]).write_bytes(b"silver")
        self.record()
        self.assertEqual(len(self.asked), 2)
        self.assertEqual(self.asked[1], self.own.load().digest)
        (self.own.records / "assets.json").unlink()
        self.record()
        self.record()
        self.assertEqual(self.asked[2:], [None])
        scenario, fixtures = self.own.records / "scenario.json", self.own.records / "fixtures"
        digest_of = self.module["digest_of"]
        # The form of before assets.json, so that such recordings stay valid.
        self.assertEqual((self.own.records / "recorded-input").read_text().split("\n")[0],
                         digest_of(scenario, self.own.records) + digest_of(fixtures, self.own.records))

    def test_a_refusal_of_the_declaration_is_the_steps_refusal(self):
        (self.own.source / ".gitignore").write_text("")
        with self.assertRaises(self.module["Invalid"]) as refused:
            self.record()
        self.assertIn("not ignored", str(refused.exception))
        self.assertEqual(self.asked, [])

    def test_an_answer_of_a_daemon_that_laid_nothing_in_is_not_taken(self):
        answer = {"kind": "app-scenario", "ok": True, "steps": 1,
                  "private_recording": "apps/own/private/scenarios/night/recorded-trees.json"}
        done = subprocess.CompletedProcess([], 0, json.dumps(answer).encode(), b"")
        directory = Path("apps/own/private/scenarios/night")
        with patch.object(subprocess, "run", return_value=done):
            self.assertEqual(self.module["ask_private"]("own", "night", directory, []), {"steps": 1})
            with self.assertRaises(self.module["Failed"]):
                self.module["ask_private"]("own", "night", directory, [], "0" * 64)


class PrivateTextTests(Base):
    """harness/private_text.py as the commit-msg hook runs it, on a worktree of the own app."""

    def setUp(self):
        super().setUp()
        self.own = Own(self.base)
        root = self.own.root
        for path in ("harness/private_text.py", "harness/scenario_assets.py", "harness/declared_names.swift"):
            (root / path).parent.mkdir(exist_ok=True)
            shutil.copy2(ROOT / path, root / path)
        (self.own.files / "lyrics_of_the_kettle.txt").write_text("alpha verse\nbravo verse\ncharlie verse\n")
        (root / ".gitignore").write_text("apps/*/src/\napps/*/private/\n")
        (root / "shared.md").write_text("copper_weathervane.dat is on main already\n")
        git(root, "init", "-q", "-b", "main")
        git(root, "add", ".")
        git(root, "commit", "-qm", "base")

    def check(self, path, content, message="[M14][x] A subject"):
        root = self.own.root
        (root / path).write_bytes(content)
        git(root, "add", "--", path)
        (self.base / "message").write_text(message + "\n")
        done = subprocess.run([sys.executable, "-I", "harness/private_text.py", str(self.base / "message")],
                              cwd=root, capture_output=True, text=True, timeout=HANG_LIMIT)
        git(root, "rm", "-qf", "--cached", "--", path)
        (root / path).unlink()
        return done.returncode, done.stderr

    def test_a_name_of_an_asset_is_refused_without_being_printed(self):
        for content in (b"open teapot_chorus.aac\n", b"see drifting_lantern_song now\n"):
            (self.own.files / NAMES[1]).write_bytes(b"one")
            (self.own.files / NAMES[2]).write_bytes(b"two")
            status, error = self.check("new.md", content)
            self.assertEqual(status, 1, error)
            self.assertIn("name of a file of the app's assets", error)
            self.assertNotIn("teapot", error)
            self.assertNotIn("lantern", error)
        status, error = self.check("new.md", b"fine\n", message="[M14][x] Use second_weathervane.dat")
        self.assertEqual(status, 1, error)

    def test_an_asset_or_a_file_named_like_one_is_refused(self):
        status, error = self.check("harmless.bin", b"copper")
        self.assertEqual(status, 1, error)
        self.assertIn("a file of a private app's assets", error)
        status, error = self.check("second_weathervane.dat", b"own content")
        self.assertEqual(status, 1, error)
        self.assertIn("named like a file of a private app's assets", error)
        self.assertNotIn("second_weathervane", error)

    def test_lines_of_a_text_asset_are_refused(self):
        status, error = self.check("new.md", b"alpha verse\nbravo verse\ncharlie verse\n")
        self.assertEqual(status, 1, error)
        self.assertIn("three or more lines", error)

    def test_names_that_main_holds_a_part_of_a_word_and_other_text_pass(self):
        for content in (b"copper_weathervane.dat\n", b"xteapot_chorus.aacx\n", b"deep\n"):
            status, error = self.check("new.md", content)
            self.assertEqual((status, error), (0, ""), content)

    def test_a_missing_directory_of_assets_stops_the_commit(self):
        shutil.rmtree(self.own.files)
        status, error = self.check("new.md", b"fine\n")
        self.assertEqual(status, 2, error)
        self.assertIn("cannot be read", error)


if __name__ == "__main__":
    unittest.main()
