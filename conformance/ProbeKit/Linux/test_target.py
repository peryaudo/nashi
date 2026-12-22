# SPDX-License-Identifier: Apache-2.0
"""Tests of target.py, the third step of a build, against stand-ins for Nashi's compiler and for
the host it would write: which sources are handed to the compiler, what is staged, what is asked
of the host, and what each failure leaves. The real tools/gen-registry writes the table and the
real runner.py judges the self-probes. None of these tests starts a compiler: the step itself
runs with Nashi's compilers in every build, and tools/build's own tests that build
(tools/build) hold it to a client compiled for the target.

Run by `tools/conform --selftest`, and so by `make check`.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
import unittest.mock

sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "..", "..", "harness"))
from hang_limit import HANG_LIMIT

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import runner  # noqa: E402
import target  # noqa: E402
import test_runner  # noqa: E402

KIT = os.path.dirname(HERE)
# Stands in for swiftc: notes its arguments, writes what it was asked to write, and for the host
# writes the stand-in of test_runner.py with the token of the stage beside it. `compiler.mode`
# names a module whose build fails.
COMPILER = r'''#!/usr/bin/env python3
import json, os, re, sys
here = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[1:]
with open(os.path.join(here, "compiler.calls"), "a") as f:
    f.write(json.dumps(args) + "\n")
module = args[args.index("-module-name") + 1]
mode = open(os.path.join(here, "compiler.mode")).read().strip() if os.path.exists(os.path.join(here, "compiler.mode")) else ""
if mode == module:
    print("%s:3:1: error: broken for the test" % [a for a in args if a.endswith(".swift")][0])
    sys.exit(1)
output = args[args.index("-o") + 1]
if module != "ProbeHost":
    for path in (output, args[args.index("-emit-module-path") + 1]):
        if mode != "writes-nothing":
            open(path, "w").close()
    sys.exit(0)
staged = os.path.join(os.path.dirname(os.path.dirname(output)), "stage")
token = re.search(r'token: String\? \{ "([0-9a-f]+)" \}', open(os.path.join(staged, "Staged.swift")).read()).group(1)
rows = open(os.path.join(staged, "RegisteredProbes.swift")).read()
behaviors = {identifier: "self-" + identifier.split("/")[2] for identifier in re.findall(r'id: "([^"]+)"', rows)}
with open(output, "w") as f:
    f.write(open(os.path.join(here, "host.py")).read().replace("@TOKEN@", token).replace("@BEHAVIORS@", json.dumps(behaviors)).replace("@ROOT@", here))
os.chmod(output, 0o755)
'''


class Scratch(unittest.TestCase):
    def setUp(self):
        self.dir = os.path.realpath(tempfile.mkdtemp(prefix="nashi-probekit-target-"))
        self.addCleanup(shutil.rmtree, self.dir, True)
        self.out = os.path.join(self.dir, "out")
        quiet = unittest.mock.patch.object(target, "OUTPUT", subprocess.DEVNULL)
        quiet.start()
        self.addCleanup(quiet.stop)
        self.compiler = os.path.join(self.dir, "swiftc")
        for name, text in (("swiftc", COMPILER), ("host.py", test_runner.HOST)):
            with open(os.path.join(self.dir, name), "w") as f:
                f.write(text)
        os.chmod(self.compiler, 0o755)
        self.flags = {"version": 1, "triple": "aarch64-nashi-linux-gnu", "swiftc": self.compiler, "clang": "/no/clang",
                      "swiftc_flags": ["-I", "/modules/include"], "clang_flags": [], "link_flags": ["-L", "/modules/lib"]}
        self.flags_path = self.write("flags.json", json.dumps(self.flags))

    def write(self, name, text):
        path = os.path.join(self.dir, name)
        with open(path, "w") as f:
            f.write(text)
        return path

    def kit(self):
        """A copy of what the step reads of ProbeKit."""
        kit = os.path.join(self.dir, "ProbeKit")
        for directory in ("Sources", os.path.join("Linux", "Host"), os.path.join("Linux", "SelfProbes")):
            shutil.copytree(os.path.join(KIT, directory), os.path.join(kit, directory), symlinks=True)
        os.makedirs(os.path.join(kit, "Linux", "Stage"))
        shutil.copyfile(os.path.join(KIT, "Linux", "Stage", "Stage.swift"), os.path.join(kit, "Linux", "Stage", "Stage.swift"))
        return kit

    def build(self, kit=KIT):
        target.build(self.flags_path, self.out, kit, 60)

    def fails(self, kit=KIT):
        with self.assertRaises(target.Failed) as caught:
            self.build(kit)
        return str(caught.exception)

    def calls(self):
        path = os.path.join(self.dir, "compiler.calls")
        if not os.path.exists(path):
            return []
        with open(path) as f:
            return [json.loads(line) for line in f]

    def launches(self):
        path = os.path.join(self.dir, "host.launches")
        if not os.path.exists(path):
            return []
        with open(path) as f:
            return [[line.split(" ")[1].split("/")[2] for line in json.loads(launch)["plan"] if line.startswith("probe ")] for launch in f]

    def sources(self, call):
        return sorted(os.path.basename(word) for word in call if word.endswith(".swift"))


class Step(Scratch):
    def test_the_core_and_the_run_loop_set_are_compiled_as_probekit_and_the_host_runs_the_self_probes_it_can(self):
        self.build()
        kit, stage, host = self.calls()
        self.assertEqual([call[call.index("-module-name") + 1] for call in (kit, stage, host)], ["ProbeKit", "ProbeStage", "ProbeHost"])
        for call in (kit, stage, host):
            self.assertEqual(call[:4], ["-target", "aarch64-nashi-linux-gnu", "-swift-version", "6"])
            self.assertIn("/modules/include", call)
            self.assertIn("/modules/lib", call)
            self.assertIn("NASHI_TARGET_PROBE_HOST", call)
        self.assertEqual([word for word in kit if word.endswith(".swift")],
                         [os.path.join(KIT, "Sources", name) for name in target.SETS["core"] + target.SETS["geometry"] + target.SETS["run-loop"] + target.SETS["uikit"]])
        self.assertEqual(self.sources(kit), ["JSONGeometry.swift", "JSONValue.swift", "Lock.swift", "Parts.swift", "ProbeRunLoop.swift", "Recorder.swift", "Registry.swift",
                                             "Snapshot.swift", "UIKitSnapshot.swift", "VirtualClock.swift"])
        probes = ["probe_ProbeKitSelfTest_Host_%s.swift" % name for name in ("crash", "environment", "modules", "ok", "timeout", "trap")]
        self.assertEqual(self.sources(stage), sorted(["RegisteredProbes.swift", "Stage.swift", "Staged.swift"] + probes))
        self.assertEqual([word for word in host if word.endswith(".swift")], [os.path.join(KIT, "Linux", "Host", "main.swift")])
        # The stage and the host are compiled against the ProbeKit just built.
        for call in (stage, host):
            self.assertIn(os.path.join(self.out, "include"), call)
            self.assertIn(os.path.join(self.out, "lib"), call)
        self.assertIn(os.path.join(self.out, "stage", "include"), host)
        self.assertEqual(self.launches(), [["ok"], ["crash", "environment", "modules", "ok"], ["environment", "modules", "ok"], ["trap"], ["timeout"]])

    def test_the_flags_it_leaves_are_those_of_step_2_with_probekit_added_and_not_the_stage(self):
        self.build()
        with open(os.path.join(self.out, "flags.json")) as f:
            flags = json.load(f)
        include, lib = os.path.join(self.out, "include"), os.path.join(self.out, "lib")
        self.assertEqual(flags, dict(self.flags, swiftc_flags=["-I", "/modules/include", "-D", "NASHI_TARGET_PROBE_HOST", "-I", include],
                                     link_flags=["-L", "/modules/lib", "-L", lib, "-Xlinker", "-rpath", "-Xlinker", lib]))
        self.assertEqual(target.read_flags(os.path.join(self.out, "flags.json")), flags)

    def test_the_staged_table_names_the_self_probes_without_run_loop(self):
        self.build()
        with open(os.path.join(self.out, "stage", "RegisteredProbes.swift")) as f:
            table = f.read()
        for name in ("crash", "environment", "modules", "ok", "timeout", "trap"):
            self.assertIn('"ProbeKitSelfTest/Host/%s"' % name, table)
        self.assertNotIn("run_loop", table)
        self.assertEqual(target.PROBE_SETS, {"run_loop": "main-queue"})
        self.assertNotIn("main-queue", target.TARGET_SETS)

    def test_a_self_probe_that_does_not_end_as_written_fails_the_step_and_leaves_no_flags(self):
        for mode, name in (("break-self-ok", "ok"), ("break-self-modules", "modules"), ("break-self-trap", "trap"), ("drop-self-print", "crash")):
            with self.subTest(mode=mode):
                self.build()
                self.assertTrue(os.path.isfile(os.path.join(self.out, "flags.json")))
                self.write("host.mode", mode)
                said = self.fails()
                self.assertIn("in the host built for aarch64-nashi-linux-gnu: the runner's self-check failed", said)
                self.assertIn("%s is " % name, said)
                self.assertFalse(os.path.lexists(os.path.join(self.out, "flags.json")))
                os.remove(os.path.join(self.dir, "host.mode"))

    def test_a_host_that_runs_a_plan_of_another_stage_fails_the_step(self):
        self.write("host.mode", "any-stage")
        self.assertIn("did not refuse a plan of another stage", self.fails())
        self.assertFalse(os.path.lexists(os.path.join(self.out, "flags.json")))

    def test_a_compiler_that_fails_fails_the_step_and_nothing_after_it_is_built_or_run(self):
        for module, built in (("ProbeKit", 1), ("ProbeStage", 2), ("ProbeHost", 3)):
            with self.subTest(module=module):
                self.write("compiler.mode", module)
                self.assertIn("ended with status 1", self.fails())
                self.assertEqual(len(self.calls()), built)
                self.assertEqual(self.launches(), [])
                self.assertFalse(os.path.lexists(os.path.join(self.out, "flags.json")))
                os.remove(os.path.join(self.dir, "compiler.calls"))

    def test_a_compiler_that_ends_well_and_writes_nothing_fails_the_step(self):
        self.write("compiler.mode", "writes-nothing")
        self.assertIn("the compiler ended with status 0 and did not write %s" % os.path.join(self.out, "include", "ProbeKit.swiftmodule"), self.fails())
        self.assertEqual(self.launches(), [])

    def test_a_compiler_that_cannot_be_run_fails_the_step(self):
        os.remove(self.compiler)
        self.assertIn("could not be run", self.fails())

    def test_what_a_failed_compiler_says_is_passed_on_and_the_tool_ends_with_status_1(self):
        self.write("compiler.mode", "ProbeKit")
        done = subprocess.run([sys.executable, "-B", os.path.join(HERE, "target.py"), "--flags", self.flags_path, "--out", self.out],
                              stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(done.returncode, 1)
        self.assertIn("%s:3:1: error: broken for the test\n" % os.path.join(KIT, "Sources", "JSONValue.swift"), done.stdout)
        self.assertEqual(done.stderr, "target.py: error: the build of the module ProbeKit for aarch64-nashi-linux-gnu ended with status 1\n")

    def test_the_tool_ends_with_status_0_and_says_what_it_built_and_what_it_left_out(self):
        done = subprocess.run([sys.executable, "-B", os.path.join(HERE, "target.py"), "--flags", self.flags_path, "--out", self.out],
                              stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual((done.returncode, done.stderr), (0, ""))
        lines = done.stdout.splitlines()
        self.assertEqual([line for line in lines if line.startswith("target.py: the source set run-loop")], [])
        for name in ("objects", "main-queue"):
            self.assertEqual(len([line for line in lines if line.startswith("target.py: the source set %s (" % name) and " waits for " in line]), 1, name)
        self.assertEqual([line for line in lines if line.startswith("target.py: the source set geometry")], [])
        self.assertIn("target.py: the self-probe run_loop is not run: it needs the source set main-queue", lines)
        self.assertEqual(lines[-1], "target.py: OK aarch64-nashi-linux-gnu: ProbeKit (core, geometry, run-loop, uikit) and the probe host are built, and 6 self-probes ended as written: "
                                    "crash, environment, modules, ok, timeout, trap")

    def test_host_bundle_metadata_flag_reaches_both_target_build_steps(self):
        self.build()
        with open(os.path.join(self.out, "flags.json")) as f:
            flags = json.load(f)
        for arguments in (self.calls()[-1], flags["swiftc_flags"]):
            self.assertIn("-D", arguments)
            self.assertEqual(arguments[arguments.index("NASHI_TARGET_PROBE_HOST") - 1], "-D")

    def test_each_architecture_is_built_for_the_triple_the_flags_name(self):
        # The step takes the triple from flags.json, which build-frameworks writes for the machine:
        # every compile is for that triple and the line that ends the step names it.
        for triple in ("aarch64-nashi-linux-gnu", "x86_64-nashi-linux-gnu"):
            with self.subTest(triple=triple):
                calls = os.path.join(self.dir, "compiler.calls")
                if os.path.exists(calls):
                    os.remove(calls)
                shutil.rmtree(self.out, ignore_errors=True)
                self.write("flags.json", json.dumps(dict(self.flags, triple=triple)))
                done = subprocess.run([sys.executable, "-B", os.path.join(HERE, "target.py"), "--flags", self.flags_path, "--out", self.out],
                                      stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual((done.returncode, done.stderr), (0, ""))
                made = self.calls()
                self.assertEqual(len(made), 3)
                for call in made:
                    self.assertEqual(call[:2], ["-target", triple])
                self.assertTrue(done.stdout.splitlines()[-1].startswith("target.py: OK %s: " % triple), done.stdout)

    def test_a_wrong_command_line_is_status_2(self):
        for arguments in ([], ["--flags", self.flags_path], ["--flags", self.flags_path, "--out", self.out, "--timeout", "0"],  # limit: rejected input, nothing runs
                          ["--flags", self.flags_path, "--out", self.out, "--timeout", "86401"], ["--flags", self.flags_path, "--out", self.out, "more"]):  # limit: rejected input, nothing runs
            with self.subTest(arguments=arguments):
                done = subprocess.run([sys.executable, "-B", os.path.join(HERE, "target.py")] + arguments, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual((done.returncode, done.stdout), (2, ""))
                self.assertEqual(self.calls(), [])

    def test_a_later_run_replaces_what_an_earlier_one_built(self):
        self.build()
        stray = os.path.join(self.out, "lib", "libOld.so")
        open(stray, "w").close()
        first = len(os.listdir(os.path.join(self.out, "self-check")))
        self.build()
        self.assertFalse(os.path.lexists(stray))
        self.assertEqual(len(os.listdir(os.path.join(self.out, "self-check"))), first)
        self.assertTrue(os.path.isfile(os.path.join(self.out, "flags.json")))

    def test_a_directory_that_is_not_this_tools_is_left_as_it_is(self):
        os.mkdir(self.out)
        kept = os.path.join(self.out, "kept.txt")
        open(kept, "w").close()
        self.assertIn("holds something this tool did not make", self.fails())
        self.assertEqual((os.listdir(self.out), self.calls()), (["kept.txt"], []))
        os.remove(kept)
        os.rmdir(self.out)
        for make in (lambda: open(self.out, "w").close(), lambda: os.symlink(self.dir, self.out)):
            with self.subTest(make=make):
                make()
                self.assertIn("is not a directory", self.fails())
                self.assertEqual(self.calls(), [])
                os.remove(self.out)

    def test_an_empty_directory_is_taken(self):
        os.mkdir(self.out)
        self.build()
        self.assertTrue(os.path.isfile(os.path.join(self.out, "flags.json")))


class Sets(Scratch):
    def test_every_source_of_probekit_belongs_to_exactly_one_set(self):
        named = [name for files in target.SETS.values() for name in files]
        self.assertEqual(sorted(named), sorted(os.listdir(os.path.join(KIT, "Sources"))))
        self.assertEqual(len(named), len(set(named)))
        self.assertEqual(target.TARGET_SETS, ("core", "geometry", "run-loop", "uikit"))
        self.assertEqual(sorted(target.WAITS), sorted(set(target.SETS) - {"core", "geometry", "run-loop", "uikit"}))
        self.assertEqual(target.set_sources(KIT), [os.path.join(KIT, "Sources", name)
                         for name in target.SETS["core"] + target.SETS["geometry"] + target.SETS["run-loop"] + target.SETS["uikit"]])

    def test_the_run_loop_set_is_two_files_and_is_built_and_its_self_probe_waits_for_the_main_queue(self):
        self.assertEqual(target.SETS["run-loop"], ("ProbeRunLoop.swift", "VirtualClock.swift"))
        self.assertIn("run-loop", target.TARGET_SETS)
        self.assertNotIn("run-loop", target.WAITS)
        self.assertEqual(target.SETS["main-queue"], ())
        self.assertIn("Dispatch", target.WAITS["main-queue"])

    def test_a_source_that_no_set_names_fails_the_step_before_anything_is_built(self):
        kit = self.kit()
        added = os.path.join(kit, "Sources", "Added.swift")
        open(added, "w").close()
        self.assertEqual(self.fails(kit), "%s belongs to no source set; name it in SETS of conformance/ProbeKit/Linux/target.py" % added)
        self.assertEqual(self.calls(), [])
        self.assertFalse(os.path.lexists(self.out))

    def test_an_entry_of_the_sources_that_is_no_source_fails_the_step(self):
        cases = (("notes.txt", lambda path: open(path, "w").close()), (".hidden.swift", lambda path: open(path, "w").close()),
                 ("Nested", os.mkdir), ("recorder.swift", lambda path: open(path, "w").close()))
        for name, make in cases:
            with self.subTest(name=name):
                kit = self.kit()
                make(os.path.join(kit, "Sources", name))
                self.assertIn("%s belongs to no source set" % os.path.join(kit, "Sources", name), self.fails(kit))
                self.assertEqual(self.calls(), [])
                shutil.rmtree(kit)

    def test_a_named_source_that_is_no_regular_file_fails_the_step(self):
        for name in ("Recorder.swift", "VirtualClock.swift"):
            for kind, make in (("a symbolic link", lambda path: os.symlink("Registry.swift", path)), ("a directory", os.mkdir), ("a FIFO", os.mkfifo)):
                with self.subTest(name=name, kind=kind):
                    kit = self.kit()
                    path = os.path.join(kit, "Sources", name)
                    os.remove(path)
                    make(path)
                    self.assertEqual(self.fails(kit), "%s is %s, not a regular file" % (path, kind))
                    self.assertEqual(self.calls(), [])
                    shutil.rmtree(kit)

    def test_a_named_source_that_is_missing_fails_the_step_whichever_set_it_is_of(self):
        for name in ("Lock.swift", "ProbeRunLoop.swift", "UIKitSnapshot.swift"):
            with self.subTest(name=name):
                kit = self.kit()
                os.remove(os.path.join(kit, "Sources", name))
                self.assertIn("the source sets name %s, which is not there" % name, self.fails(kit))
                self.assertEqual(self.calls(), [])
                shutil.rmtree(kit)

    def test_sets_that_do_not_fit_one_another_fail_the_step(self):
        kit = self.kit()
        for change in (dict(SETS=dict(target.SETS, more=("Lock.swift",))), dict(TARGET_SETS=("core", "none")),
                       dict(WAITS={}), dict(PROBE_SETS={"run_loop": "none"})):
            with self.subTest(change=change):
                with unittest.mock.patch.multiple(target, **change):
                    self.fails(kit)
                self.assertEqual(self.calls(), [])


class Flags(Scratch):
    def test_a_flags_file_that_is_not_one_is_refused_before_anything_is_built(self):
        wrong = [dict(self.flags, version=2), dict(self.flags, version=True), dict(self.flags, triple=3), dict(self.flags, triple=""),
                 dict(self.flags, swiftc=""), dict(self.flags, swiftc_flags="-I"), dict(self.flags, link_flags=[1]), dict(self.flags, clang_flags=[""]),
                 dict(self.flags, more=1), {key: value for key, value in self.flags.items() if key != "clang"}, [self.flags], None]
        for document in wrong:
            with self.subTest(document=document):
                self.write("flags.json", json.dumps(document))
                self.assertIn("is not a flags.json of version 1", self.fails())
        for text in ("{", '{"version": 1, "version": 1}', "NaN"):
            with self.subTest(text=text):
                self.write("flags.json", text)
                self.fails()
        os.remove(self.flags_path)
        self.assertIn("cannot be examined", self.fails())
        os.mkdir(self.flags_path)
        self.assertIn("a directory, not a regular file", self.fails())
        os.rmdir(self.flags_path)
        os.mkfifo(self.flags_path)
        self.assertIn("a FIFO, not a regular file", self.fails())
        self.assertEqual(self.calls(), [])
        self.assertFalse(os.path.lexists(self.out))


class SelfCheck(unittest.TestCase):
    """What runner.Runner.self_check requires of the probes it is given."""

    def runner(self):
        root = tempfile.mkdtemp(prefix="nashi-probekit-target-")
        self.addCleanup(shutil.rmtree, root, True)
        made = runner.Runner(root, gateway=["/no/gateway"], limiter=[], host=os.path.join(root, "no-host"))
        made.self_probes = os.path.join(HERE, "SelfProbes")
        return made

    def check(self, names, without):
        made = self.runner()
        own = {name: probe for name, probe in made.own_probes().items() if name in names}
        with self.assertRaises(runner.Stop) as caught:
            made.self_check(own, "0" * 64, "UTC", without)
        return caught.exception.message

    def test_every_self_probe_is_required_unless_it_is_named_as_left_out(self):
        every = set(runner.SELF_PROBES)
        refused = "the runner's self-check was given other probes than its own"
        self.assertIn(refused, self.check(every - {"run_loop"}, ()))
        self.assertIn(refused, self.check(every, ("run_loop",)))
        self.assertIn(refused, self.check(every - {"run_loop", "trap"}, ("run_loop",)))
        self.assertIn(refused, self.check(every - {"ok"}, ("ok",)))
        self.assertIn(refused, self.check(every, ("other",)))
        # Given its own probes it goes on to the host, which is not there.
        self.assertNotIn(refused, self.check(every, ()))
        self.assertNotIn(refused, self.check(every - {"run_loop"}, ("run_loop",)))

    def test_own_probes_leaves_out_what_it_is_told_to_and_nothing_else(self):
        made = self.runner()
        self.assertEqual(sorted(made.own_probes()), sorted(runner.SELF_PROBES))
        self.assertEqual(sorted(made.own_probes(("run_loop",))), sorted(set(runner.SELF_PROBES) - {"run_loop"}))


if __name__ == "__main__":
    unittest.main()
