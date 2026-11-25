#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of toolchain/build, run by `make check`.

No compiler is built here. Every test runs the tool as a command on a checkout that the real
toolchain/fetch made from fixture repositories; the fixture `swift` repository carries a stand-in
for upstream's `utils/build-script` (STANDIN below) that records how it was called, works through
numbered steps it marks in the build tree, and leaves a stand-in `swiftc`. `df` and `du` on PATH
are stand-ins that answer from files, so that the disk rule is tried at its boundary, and `clang`
is a stand-in that records how the tool looked for libuuid and answers from a file. Nothing here
touches the real checkout or the real build tree.
"""
import importlib.machinery
import importlib.util
import json
import os
import platform
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TOOL = os.path.join(ROOT, "toolchain", "build")
FETCH = os.path.join(ROOT, "toolchain", "fetch")
REAL_GIT = shutil.which("git")
VERSION = "9.8.7"
RELEASE = "swift-%s-RELEASE" % VERSION
REPOSITORIES = (("swift", "swift"), ("llvm-project", "llvm-project"), ("cmark", "swift-cmark"),
                ("swift-syntax", "swift-syntax"))
GIB = 1 << 30
HELLO = "hello, world from 2 words"

STANDIN = r'''#!/usr/bin/env python3
import json, os, subprocess, sys, time
d = os.environ["STANDIN_DIR"]
with open(os.path.join(d, "plan.json")) as f:
    plan = json.load(f)
argv = sys.argv[1:]
tree = os.path.join(os.environ["SWIFT_BUILD_ROOT"], argv[argv.index("--build-subdir") + 1])
os.makedirs(tree, exist_ok=True)
limits = {}
with open("/proc/self/cgroup") as f:
    group = f.read().strip().split("::", 1)[-1]
for name in ("memory.max", "cpu.max"):
    try:
        with open("/sys/fs/cgroup" + group + "/" + name) as f:
            limits[name] = f.read().strip()
    except OSError:
        limits[name] = None
child = None
if plan.get("child"):
    child = subprocess.Popen(["sleep", "300"]).pid
with open(os.path.join(d, "calls.jsonl"), "a") as f:
    f.write(json.dumps({"argv": argv, "pid": os.getpid(), "child": child, "limits": limits, "cwd": os.getcwd(),
                        "env": {k: os.environ.get(k) for k in ("SWIFT_BUILD_ROOT", "SWIFT_SOURCE_ROOT",
                                                               "PYTHONDONTWRITEBYTECODE")},
                        "cmake": [os.environ.get(k) for k in ("CMAKE_INCLUDE_PATH", "CMAKE_LIBRARY_PATH")]}) + "\n")
for i in range(1, plan.get("steps", 1) + 1):
    mark = os.path.join(tree, "step-%d" % i)
    if os.path.exists(mark):
        print("standin: step %d was done" % i, flush=True)
        continue
    gate = os.path.join(d, "gate-%d" % i)
    if os.path.exists(gate):
        open(os.path.join(d, "waiting-%d" % i), "w").close()
        while os.path.exists(gate):
            time.sleep(0.02)
    open(mark, "w").close()
    print("standin: step %d done" % i, flush=True)
swiftc = os.path.join(tree, "swift-linux-" + os.uname().machine, "bin", "swiftc")
kind = plan.get("swiftc", "good")
if os.path.exists(swiftc):
    os.unlink(swiftc)
if kind != "none":
    os.makedirs(os.path.dirname(swiftc), exist_ok=True)
    program = {"good": "echo '%s'" % plan["hello"], "wrong": "echo 'hello, world'", "silent": "true",
               "crashes": "echo '%s'; exit 3" % plan["hello"]}.get(kind, "true")
    with open(swiftc, "w") as f:
        f.write("#!/bin/sh\n")
        if kind == "fails":
            f.write("echo 'standin swiftc: error' >&2\nexit 1\n")
        else:
            f.write('grep -q joined "$1" || exit 9\n[ "$2" = -o ] || exit 9\n'
                    'printf \'#!/bin/sh\\n%s\\n\' > "$3"\nchmod +x "$3"\n' % program.replace("'", "'\\''"))
    os.chmod(swiftc, 0o644 if kind == "not-executable" else 0o755)
sys.stdout.write(plan.get("tail", ""))
sys.stdout.flush()
sys.exit(plan.get("exit", 0))
'''

FAKE_DF = r'''#!/bin/sh
if [ -f "$STANDIN_DIR/df" ]; then
  read -r size available < "$STANDIN_DIR/df"
  case "$size" in
    fail) echo "df: standin failure" >&2; exit 1 ;;
    garbage) echo "Filesystem 1-blocks Used Available Capacity Mounted on"; echo "nonsense"; exit 0 ;;
    zero) echo "Filesystem 1-blocks Used Available Capacity Mounted on"; echo "/dev/x 0 0 0 0% /"; exit 0 ;;
  esac
  echo "Filesystem 1-blocks Used Available Capacity Mounted on"
  echo "/dev/standin $size 0 $available 0% /"
  exit 0
fi
echo "df: no standin answer" >&2
exit 1
'''

FAKE_DU = r'''#!/bin/sh
for last; do :; done
echo "$last" >> "$STANDIN_DIR/du-calls"
if [ -f "$STANDIN_DIR/du" ]; then
  read -r bytes < "$STANDIN_DIR/du"
  case "$bytes" in
    fail) echo "du: standin failure" >&2; exit 1 ;;
  esac
  printf '%s\t%s\n' "$bytes" "$last"
  exit 0
fi
printf '4096\t%s\n' "$last"
'''

FAKE_CLANG = r'''#!/usr/bin/env python3
import json, os, signal, sys
d = os.environ["STANDIN_DIR"]
with open(os.path.join(d, "clang-calls.jsonl"), "a") as f:
    f.write(json.dumps({"argv": sys.argv[1:], "stdin": sys.stdin.read(),
                        "env": {k: os.environ.get(k) for k in ("CPATH", "C_INCLUDE_PATH", "LIBRARY_PATH")}}) + "\n")
try:
    with open(os.path.join(d, "clang")) as f:
        answer = f.read().strip()
except FileNotFoundError:
    sys.exit(0)
if answer == "killed":
    os.kill(os.getpid(), signal.SIGKILL)
print("<stdin>:1:10: fatal error: 'uuid/uuid.h' file not found\n1 error generated.", file=sys.stderr)
sys.exit(int(answer))
'''


def load_tool():
    loader = importlib.machinery.SourceFileLoader("nashi_toolchain_build", TOOL)
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    sys.dont_write_bytecode = True
    loader.exec_module(module)
    return module


TOOL_MODULE = load_tool()
TREE_BYTES = TOOL_MODULE.TREE_BYTES


def real_git(*args, cwd=None):
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    run = subprocess.run((REAL_GIT, "-c", "user.name=t", "-c", "user.email=t@example.invalid", "-c", "commit.gpgsign=false",
                          "-c", "tag.gpgsign=false", "-c", "init.defaultBranch=main") + args,
                         cwd=cwd, env=env, capture_output=True, text=True)
    if run.returncode != 0:
        raise AssertionError("git %s failed: %s" % (" ".join(args), run.stderr))
    return run.stdout.strip()


def alive(pid):
    try:
        with open("/proc/%d/stat" % pid) as f:
            return f.read().rsplit(")", 1)[1].split()[0] != "Z"
    except FileNotFoundError:
        return False


def scope_available():
    try:
        return subprocess.run(("systemd-run", "--user", "--scope", "-q", "-p", "MemoryMax=1G", "true"),
                              capture_output=True).returncode == 0
    except OSError:
        return False


class Case(unittest.TestCase):
    """A checkout of four fixture repositories at their pins, made once and copied for each test."""

    @classmethod
    def setUpClass(cls):
        cls.base = tempfile.mkdtemp(prefix="nashi-build-test-")
        mirror = os.path.join(cls.base, "mirror")
        entries = []
        for name, remote in REPOSITORIES:
            work = os.path.join(cls.base, "work", name)
            os.makedirs(work)
            real_git("init", "-q", work)
            with open(os.path.join(work, "README"), "w") as f:
                f.write(name + "\n")
            if name == "swift":
                os.mkdir(os.path.join(work, "utils"))
                script = os.path.join(work, "utils", "build-script")
                with open(script, "w") as f:
                    f.write(STANDIN)
                os.chmod(script, 0o755)
            real_git("add", "-A", cwd=work)
            real_git("commit", "-q", "-m", "fixture", cwd=work)
            real_git("tag", RELEASE, cwd=work)
            bare = os.path.join(mirror, "swiftlang", remote + ".git")
            os.makedirs(os.path.dirname(bare), exist_ok=True)
            real_git("clone", "-q", "--bare", work, bare)
            entries.append({"name": name, "repository": "https://github.com/swiftlang/%s.git" % remote, "tag": RELEASE,
                            "commit": real_git("rev-parse", "HEAD", cwd=work)})
        cls.pins = os.path.join(cls.base, "pins", "PINS.json")
        os.mkdir(os.path.dirname(cls.pins))
        with open(cls.pins, "w") as f:
            json.dump({"schema": 1, "swift_version": VERSION,
                       "source": {"repository": "https://github.com/swiftlang/swift.git", "tag": RELEASE,
                                  "file": "utils/update_checkout/update-checkout-config.json", "scheme": "release/" + VERSION},
                       "repositories": entries}, f)
        with open(os.path.join(os.path.dirname(cls.pins), "SWIFT_VERSION"), "w") as f:
            f.write(VERSION + "\n")
        cls.template = os.path.join(cls.base, "template")
        run = subprocess.run((FETCH, "--pins", cls.pins, "--mirror", mirror), capture_output=True, text=True,
                             env=dict(os.environ, NASHI_TOOLCHAIN_DIR=cls.template))
        if run.returncode != 0:
            raise AssertionError("toolchain/fetch could not make the fixture checkout: " + run.stdout + run.stderr)
        os.unlink(os.path.join(cls.template, ".nashi-fetch.lock"))
        cls.bin = os.path.join(cls.base, "bin")
        os.mkdir(cls.bin)
        for name, text in (("df", FAKE_DF), ("du", FAKE_DU), ("clang", FAKE_CLANG)) + tuple(
                (tool, "#!/bin/sh\nexit 0\n") for tool in ("cmake", "ninja", "clang++", "swiftc")):
            with open(os.path.join(cls.bin, name), "w") as f:
                f.write(text)
            os.chmod(os.path.join(cls.bin, name), 0o755)

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.base, ignore_errors=True)

    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="case-", dir=self.base)
        self.root = os.path.join(self.dir, "toolchain")
        shutil.copytree(self.template, self.root, symlinks=True)
        self.build = os.path.join(self.root, "build")
        self.log = os.path.join(self.build, "nashi-build.log")
        self.standin = os.path.join(self.dir, "standin")
        os.mkdir(self.standin)
        self.env = dict(os.environ, NASHI_TOOLCHAIN_DIR=self.root, STANDIN_DIR=self.standin,
                        PATH=self.bin + os.pathsep + os.environ["PATH"])
        self.plan()
        self.df(1000 * GIB, 500 * GIB)
        self.pids = []
        self.addCleanup(self.reap)

    def reap(self):
        for call in self.calls():
            self.pids += [call["pid"]] + ([call["child"]] if call["child"] else [])
        for pid in self.pids:
            try:
                os.kill(pid, signal.SIGKILL)
            except ProcessLookupError:
                pass

    # ------------------------------------------------------------------------------- helpers

    def plan(self, **plan):
        plan.setdefault("hello", HELLO)
        with open(os.path.join(self.standin, "plan.json"), "w") as f:
            json.dump(plan, f)

    def put(self, name, text=""):
        path = os.path.join(self.standin, name)
        with open(path + ".new", "w") as f:
            f.write(text)
        os.replace(path + ".new", path)

    def df(self, size, available):
        self.put("df", "%s %s\n" % (size, available))

    def calls(self, name="calls.jsonl"):
        try:
            with open(os.path.join(self.standin, name)) as f:
                return [json.loads(line) for line in f]
        except FileNotFoundError:
            return []

    def tool(self, *args, env=None):
        return subprocess.run((TOOL,) + args, env=env or self.env, capture_output=True, text=True, timeout=60,
                              stdin=subprocess.DEVNULL)

    def start(self, *args):
        """Start a job that must be accepted; its pid."""
        run = self.tool("--pins", self.pins, *args)
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        match = re.match(r"toolchain/build: started, pid ([0-9]+), ([0-9]+) compile jobs; log (\S+)\n\Z", run.stdout)
        self.assertIsNotNone(match, run.stdout)
        self.assertEqual(match.group(3), self.log)
        self.pids.append(int(match.group(1)))
        return int(match.group(1))

    def refused(self, *args, status=1, env=None):
        """Try to start a job that must not be accepted; what the tool wrote."""
        before = len(self.calls())
        run = self.tool("--pins", self.pins, *args, env=env)
        self.assertEqual(run.returncode, status, run.stdout + run.stderr)
        self.assertNotIn("started", run.stdout)
        time.sleep(0.3)
        self.assertEqual(len(self.calls()), before, "the build was run although the tool refused")
        return run.stderr

    def status(self):
        run = self.tool("--status")
        self.assertEqual(run.stderr, "")
        self.assertEqual(run.stdout.count("\n"), 1, run.stdout)
        return run.returncode, run.stdout

    def wait(self, condition, what, seconds=30):
        deadline = time.monotonic() + seconds
        while not condition():
            if time.monotonic() > deadline:
                log = open(self.log).read() if os.path.exists(self.log) else "(no log)"
                self.fail("timed out waiting for %s; the log:\n%s" % (what, log))
            time.sleep(0.05)

    def finish(self, seconds=30):
        """Wait until no job runs; (exit status of --status, its line)."""
        self.wait(lambda: self.status()[0] != 4, "the job to end", seconds)
        return self.status()

    def waiting(self, step):
        self.wait(lambda: os.path.exists(os.path.join(self.standin, "waiting-%d" % step)), "the build to reach step %d" % step)

    def log_lines(self):
        with open(self.log) as f:
            return f.read().split("\n")

    def exit_line(self):
        """The fields of the log's last line, which must be an exit line: (status, bytes, text)."""
        lines = self.log_lines()
        self.assertEqual(lines[-1], "", "the log does not end with a newline")
        match = re.match(r"toolchain/build: exit ([0-9]+) after ([0-9]+) s, build tree ([0-9]+|unknown) bytes: (.+)\Z", lines[-2])
        self.assertIsNotNone(match, lines[-2])
        return int(match.group(1)), match.group(3), match.group(4)

    def run_to_end(self, *args, **plan):
        self.plan(**plan)
        self.start(*args)
        code, line = self.finish()
        status, size, text = self.exit_line()
        self.assertEqual(line, self.log_lines()[-2] + "\n")
        self.assertEqual(code, 0 if status == 0 else 1)
        return status, text


class Building(Case):
    def test_a_build_that_succeeds_ends_with_exit_0_and_the_hello_world_ran(self):
        status, text = self.run_to_end(steps=2)
        self.assertEqual(status, 0, text)
        compiler = os.path.join(self.build, "nashi", "swift-linux-" + platform.machine(), "bin", "swiftc")
        self.assertEqual(text, "built %s; the hello-world ran" % compiler)
        lines = self.log_lines()
        self.assertRegex(lines[0], r"\Atoolchain/build: start [0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z pid [0-9]+ jobs [0-9]+: "
                         + re.escape(os.path.join(self.root, "swift", "utils", "build-script")) + " ")
        self.assertEqual(lines[1:3], ["standin: step 1 done", "standin: step 2 done"])
        self.assertEqual(self.exit_line()[1], "4096")
        with open(os.path.join(self.build, "nashi-hello", "hello.swift")) as f:
            self.assertIn("print(", f.read())

    def test_the_build_is_upstreams_script_with_bounded_jobs_and_one_link_job(self):
        status, text = self.run_to_end()
        self.assertEqual(status, 0, text)
        (call,) = self.calls()
        argv = call["argv"]
        cores = len(os.sched_getaffinity(0))
        with open("/proc/meminfo") as f:
            memory = int(re.search(r"MemTotal:\s+([0-9]+) kB", f.read()).group(1)) * 1024
        jobs = max(1, min(cores, memory // (3 * GIB)))
        self.assertEqual(argv[argv.index("--jobs") + 1], str(jobs))
        self.assertEqual(argv.count("--jobs"), 1)
        self.assertFalse([a for a in argv if a.startswith("-j")], argv)
        self.assertIn("--extra-cmake-options=-DLLVM_PARALLEL_LINK_JOBS=1,-DSWIFT_PARALLEL_LINK_JOBS=1", argv)
        self.assertEqual(argv[argv.index("--build-subdir") + 1], "nashi")
        self.assertIn("--release", argv)
        self.assertEqual(argv[argv.index("--bootstrapping") + 1], "hosttools")
        for unwanted in ("--test", "-t", "--install-all", "--foundation", "--swiftpm", "--lldb", "--debug", "--reconfigure",
                         "--clean"):
            self.assertNotIn(unwanted, argv)
        self.assertEqual(call["env"], {"SWIFT_BUILD_ROOT": self.build, "SWIFT_SOURCE_ROOT": self.root,
                                       "PYTHONDONTWRITEBYTECODE": "1"})
        self.assertIn("jobs %d: " % jobs, self.log_lines()[0])

    def test_jobs_option_sets_the_compile_jobs(self):
        status, text = self.run_to_end("--jobs", "1")
        self.assertEqual(status, 0, text)
        argv = self.calls()[0]["argv"]
        self.assertEqual(argv[argv.index("--jobs") + 1], "1")

    def test_the_build_runs_in_a_cgroup_that_bounds_memory_and_cpu(self):
        if not scope_available():
            self.skipTest("no systemd user scope on this machine: harness/limited falls back to ulimit")
        status, text = self.run_to_end("--jobs", "1")
        self.assertEqual(status, 0, text)
        limits = self.calls()[0]["limits"]
        with open("/proc/meminfo") as f:
            memory = int(re.search(r"MemTotal:\s+([0-9]+) kB", f.read()).group(1)) * 1024
        self.assertRegex(limits["memory.max"] or "", r"\A[0-9]+\Z")
        self.assertLessEqual(int(limits["memory.max"]), memory - 2 * GIB + 4096)
        self.assertGreater(int(limits["memory.max"]), 0)
        quota, period = (limits["cpu.max"] or "max 1").split()
        self.assertEqual(int(quota), int(period))

    def test_a_build_that_fails_ends_with_exit_1_and_its_status(self):
        status, text = self.run_to_end(exit=7)
        self.assertEqual((status, text), (1, "the build ended with status 7"))
        self.assertFalse(os.path.exists(os.path.join(self.build, "nashi-hello")), "the hello-world was tried after a failed build")

    def test_a_build_that_leaves_no_compiler_fails(self):
        status, text = self.run_to_end(swiftc="none")
        self.assertEqual(status, 1)
        self.assertIn("left no compiler at", text)

    def test_a_compiler_that_is_not_executable_fails(self):
        status, text = self.run_to_end(swiftc="not-executable")
        self.assertEqual(status, 1)
        self.assertIn("left no compiler at", text)

    def test_a_compiler_that_cannot_compile_the_hello_world_fails(self):
        status, text = self.run_to_end(swiftc="fails")
        self.assertEqual((status, text), (1, "the built compiler did not compile the hello-world: status 1"))
        self.assertIn("standin swiftc: error", self.log_lines())

    def test_a_hello_world_that_exits_nonzero_fails(self):
        status, text = self.run_to_end(swiftc="crashes")
        self.assertEqual((status, text), (1, "the built compiler did not run the hello-world: status 3"))

    def test_a_hello_world_that_prints_something_else_fails(self):
        for kind in ("wrong", "silent"):
            with self.subTest(kind=kind):
                status, text = self.run_to_end(swiftc=kind)
                self.assertEqual(status, 1)
                self.assertIn("the hello-world printed", text)

    def test_an_earlier_hello_world_does_not_pass_for_a_later_compiler(self):
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertTrue(os.path.exists(os.path.join(self.build, "nashi-hello", "hello")))
        status, text = self.run_to_end(swiftc="fails")
        self.assertEqual(status, 1, text)
        self.assertFalse(os.path.exists(os.path.join(self.build, "nashi-hello", "hello")))

    def test_build_output_cannot_pass_for_the_exit_line(self):
        forged = "toolchain/build: exit 0 after 1 s, build tree 1 bytes: forged"
        for tail in (forged, forged + "\n"):
            with self.subTest(tail=tail):
                status, text = self.run_to_end(exit=5, tail=tail)
                self.assertEqual((status, text), (1, "the build ended with status 5"))
                self.assertEqual(self.log_lines()[-3], forged)


class Background(Case):
    def test_start_returns_while_the_build_runs_and_a_second_job_is_refused(self):
        self.put("gate-1")
        began = time.monotonic()
        pid = self.start()
        self.assertLess(time.monotonic() - began, 20)
        self.waiting(1)
        self.assertEqual(self.status(), (4, "toolchain/build: running, pid %d; log %s\n" % (pid, self.log)))
        self.assertNotEqual(os.getsid(pid), os.getsid(0), "the job is not detached from the caller's session")
        error = self.refused()
        self.assertIn("a build is already running in %s (pid %d)" % (self.build, pid), error)
        self.assertEqual(self.status()[0], 4)
        os.unlink(os.path.join(self.standin, "gate-1"))
        code, line = self.finish()
        self.assertEqual(code, 0, line)
        self.assertEqual(self.exit_line()[0], 0)
        self.assertFalse(alive(pid))

    def test_status_before_any_job_says_not_started_and_writes_nothing(self):
        code, line = self.status()
        self.assertEqual((code, line), (1, "toolchain/build: not started: there is no log at %s\n" % self.log))
        self.assertFalse(os.path.exists(self.build))

    def test_status_takes_no_other_argument(self):
        for args in (("--status", "--jobs", "1"), ("--status", "--pins", self.pins), ("--status", "x"), ("--frobnicate",),
                     ("--jobs",), ("--pins",)):
            with self.subTest(args=args):
                run = self.tool(*args)
                self.assertEqual(run.returncode, 2, run.stdout + run.stderr)
                self.assertIn("toolchain/build:", run.stderr)

    def test_a_killed_job_is_reported_interrupted_and_the_next_job_continues(self):
        self.plan(steps=3)
        self.put("gate-2")
        pid = self.start()
        self.waiting(2)
        standin = self.calls()[0]["pid"]
        os.kill(pid, signal.SIGKILL)
        self.wait(lambda: not alive(pid), "the job to die")
        # The build itself still lives and holds the lock: no second build on the same tree.
        self.assertEqual(self.status()[0], 4)
        self.assertIn("already running", self.refused())
        os.kill(standin, signal.SIGKILL)
        self.wait(lambda: self.status()[0] != 4, "the lock to be released")
        code, line = self.status()
        self.assertEqual(code, 1)
        self.assertIn("interrupted", line)
        self.assertIn("run toolchain/build to continue", line)

        os.unlink(os.path.join(self.standin, "gate-2"))
        self.start()
        code, line = self.finish()
        self.assertEqual(code, 0, line)
        lines = self.log_lines()
        self.assertEqual([l for l in lines if l.startswith("standin: ")],
                         ["standin: step 1 done", "standin: step 1 was done", "standin: step 2 done", "standin: step 3 done"])
        self.assertEqual(len([l for l in lines if l.startswith("toolchain/build: start ")]), 2)
        self.assertEqual(len([l for l in lines if l.startswith("toolchain/build: exit ")]), 1)
        self.assertEqual(self.calls()[0]["argv"], self.calls()[1]["argv"])

    def test_a_job_told_to_stop_ends_the_whole_build_and_writes_its_exit_line(self):
        for number in (signal.SIGTERM, signal.SIGINT):
            with self.subTest(signal=number):
                self.plan(steps=2, child=True)
                self.put("gate-1")
                before = len(self.calls())
                pid = self.start()
                self.wait(lambda: len(self.calls()) > before, "the build to start")
                call = self.calls()[-1]
                self.waiting(1)
                os.kill(pid, number)
                code, line = self.finish()
                self.assertEqual(code, 1, line)
                status, size, text = self.exit_line()
                self.assertEqual((status, text), (1, "stopped by signal %d; run toolchain/build again to continue" % number))
                self.assertFalse(alive(call["pid"]), "the build outlived its job")
                self.assertFalse(alive(call["child"]), "a child of the build outlived its job")
                self.assertFalse(os.path.exists(os.path.join(self.build, "nashi", "step-1")))
                os.unlink(os.path.join(self.standin, "waiting-1"))

    def test_asking_whether_a_job_runs_takes_no_lock(self):
        self.assertEqual(self.run_to_end()[0], 0)
        ended = self.log_lines()[-2] + "\n"
        # What --status does, held open: neither another --status nor a start may take it for a job.
        probe = TOOL_MODULE.open_regular(os.path.join(self.build, "nashi-build.lock"), os.O_RDONLY)
        self.addCleanup(os.close, probe)
        self.assertIs(TOOL_MODULE.locked(probe), False)
        self.assertEqual(self.status(), (0, ended))
        self.put("gate-1")
        os.unlink(os.path.join(self.build, "nashi", "step-1"))
        pid = self.start()
        self.assertIs(TOOL_MODULE.locked(probe), True)
        self.waiting(1)
        self.assertEqual(self.status(), (4, "toolchain/build: running, pid %d; log %s\n" % (pid, self.log)))
        os.unlink(os.path.join(self.standin, "gate-1"))
        self.assertEqual(self.finish()[0], 0)
        self.assertIs(TOOL_MODULE.locked(probe), False)

    def test_status_calls_beside_each_other_and_beside_a_start_see_no_job_that_does_not_run(self):
        self.assertEqual(self.run_to_end()[0], 0)
        ended = self.log_lines()[-2] + "\n"

        def poll(count):
            return [subprocess.Popen((TOOL, "--status"), env=self.env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                     stderr=subprocess.PIPE, text=True) for _ in range(count)]

        def answers(polls):
            return [(p.communicate(timeout=60), p.returncode) for p in polls]

        for _ in range(4):
            self.assertEqual(answers(poll(12)), [((ended, ""), 0)] * 12)
        self.put("gate-1")
        os.unlink(os.path.join(self.build, "nashi", "step-1"))
        polls = poll(12)
        pid = self.start()
        for (out, err), code in answers(polls):
            self.assertEqual(err, "")
            self.assertIn(code, (0, 4), out)
            if code == 0:
                self.assertEqual(out, ended)
            else:
                self.assertRegex(out, r"\Atoolchain/build: running, pid (unknown|%d); log " % pid)
        self.waiting(1)
        self.assertEqual(answers(poll(12)), [(("toolchain/build: running, pid %d; log %s\n" % (pid, self.log), ""), 4)] * 12)
        os.unlink(os.path.join(self.standin, "gate-1"))
        self.assertEqual(self.finish()[0], 0)

    def test_a_finished_build_can_be_run_again(self):
        self.assertEqual(self.run_to_end(steps=2)[0], 0)
        self.assertEqual(self.run_to_end(steps=2)[0], 0)
        lines = self.log_lines()
        self.assertEqual([l for l in lines if l.startswith("standin: ")],
                         ["standin: step 1 done", "standin: step 2 done", "standin: step 1 was done", "standin: step 2 was done"])
        self.assertEqual(len([l for l in lines if l.startswith("toolchain/build: exit 0 ")]), 2)

    def test_a_failed_job_is_followed_by_one_that_succeeds(self):
        self.assertEqual(self.run_to_end(exit=2)[0], 1)
        self.assertEqual(self.status()[0], 1)
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertEqual(self.status()[0], 0)


class Disk(Case):
    def test_a_start_that_would_leave_less_than_a_tenth_free_is_refused(self):
        size = 1000 * GIB
        self.df(size, size // 10 + TREE_BYTES - 1)
        error = self.refused()
        self.assertIn("less than 10% free", error)
        self.assertFalse(os.path.exists(self.build), "a refused start made the build directory")
        self.df(size, size // 10 + TREE_BYTES)
        self.assertEqual(self.run_to_end()[0], 0)

    def test_the_estimate_covers_the_tree_that_was_measured(self):
        self.assertGreaterEqual(TREE_BYTES, 7917219840)  # toolchain/README.md, "Measured"

    def test_what_the_build_tree_already_holds_is_not_counted_twice(self):
        size = 1000 * GIB
        os.mkdir(self.build)
        self.put("du", "%d\n" % (TREE_BYTES - 10 * GIB))
        self.df(size, size // 10 + 10 * GIB - 1)
        self.assertIn("less than 10% free", self.refused())
        with open(os.path.join(self.standin, "du-calls")) as f:
            self.assertEqual(set(f.read().split()), {self.build})
        self.df(size, size // 10 + 10 * GIB)
        self.assertEqual(self.run_to_end()[0], 0)

    def test_a_tree_larger_than_the_estimate_needs_only_the_tenth(self):
        size = 1000 * GIB
        os.mkdir(self.build)
        self.put("du", "%d\n" % (TREE_BYTES * 3))
        self.df(size, size // 10 - 1)
        self.assertIn("less than 10% free", self.refused())
        self.df(size, size // 10)
        self.assertEqual(self.run_to_end()[0], 0)

    def test_disk_numbers_that_cannot_be_read_stop_the_tool_with_status_3(self):
        for answer, said in (("fail x", "df exited with status 1: df: standin failure"), ("garbage x", "df printed"),
                             ("zero x", "df printed"), ("12x 5", "df printed"), ("100 -5", "df printed")):
            with self.subTest(answer=answer):
                self.put("df", answer + "\n")
                error = self.refused(status=3)
                self.assertIn("cannot read the free disk space", error)
                self.assertIn(said, error)

    def test_a_build_tree_that_cannot_be_measured_stops_the_tool_with_status_3(self):
        os.mkdir(self.build)
        for answer in ("fail", "many"):
            with self.subTest(answer=answer):
                self.put("du", answer + "\n")
                self.assertIn("cannot measure the build tree", self.refused(status=3))

    def test_a_running_build_is_stopped_when_less_than_a_tenth_is_free(self):
        self.plan(steps=2, child=True)
        self.put("gate-1")
        self.start()
        self.waiting(1)
        call = self.calls()[0]
        time.sleep(6)  # more than one period of the disk check, with enough space
        self.assertEqual(self.status()[0], 4)
        self.df(1000, 99)
        code, line = self.finish()
        self.assertEqual(code, 1, line)
        status, size, text = self.exit_line()
        self.assertEqual(status, 1)
        self.assertIn("99 of 1000 bytes of the disk are available, less than 10%", text)
        self.assertFalse(alive(call["pid"]))
        self.assertFalse(alive(call["child"]))

    def test_a_tenth_free_exactly_does_not_stop_a_running_build(self):
        self.put("gate-1")
        self.start()
        self.waiting(1)
        self.df(1000, 100)
        time.sleep(7)
        self.assertEqual(self.status()[0], 4)
        os.unlink(os.path.join(self.standin, "gate-1"))
        self.assertEqual(self.finish()[0], 0)

    def test_a_disk_that_cannot_be_read_during_the_build_ends_it_with_exit_3(self):
        self.put("gate-1")
        self.start()
        self.waiting(1)
        call = self.calls()[0]
        self.put("df", "fail x\n")
        code, line = self.finish()
        self.assertEqual(code, 1, line)
        status, size, text = self.exit_line()
        self.assertEqual(status, 3)
        self.assertIn("cannot read the free disk space", text)
        self.assertFalse(alive(call["pid"]))

    def test_a_tree_that_cannot_be_measured_at_the_end_is_not_a_success(self):
        self.put("gate-1")
        self.start()
        self.waiting(1)
        self.put("du", "fail\n")
        os.unlink(os.path.join(self.standin, "gate-1"))
        code, line = self.finish()
        self.assertEqual(code, 1, line)
        status, size, text = self.exit_line()
        self.assertEqual((status, size), (3, "unknown"))
        self.assertIn("the hello-world ran; cannot measure the build tree", text)


class Refusals(Case):
    def test_a_changed_checkout_is_refused(self):
        with open(os.path.join(self.root, "cmark", "README"), "a") as f:
            f.write("patched\n")
        error = self.refused()
        self.assertIn("cmark: FAILED", error)
        self.assertIn("is not at its pins", error)
        self.assertFalse(os.path.exists(self.build))

    def test_a_missing_repository_is_refused(self):
        shutil.rmtree(os.path.join(self.root, "swift-syntax"))
        self.assertIn("swift-syntax: FAILED", self.refused())

    def test_a_missing_checkout_directory_is_refused(self):
        shutil.rmtree(self.root)
        self.assertIn("is not at its pins", self.refused())
        self.assertFalse(os.path.exists(self.root))

    def test_a_relative_toolchain_directory_is_a_usage_error(self):
        env = dict(self.env, NASHI_TOOLCHAIN_DIR="relative/dir")
        self.assertIn("NASHI_TOOLCHAIN_DIR must be an absolute path", self.refused(status=2, env=env))
        run = self.tool("--status", env=env)
        self.assertEqual(run.returncode, 2, run.stdout + run.stderr)

    def test_bad_job_counts_are_usage_errors(self):
        for value in ("0", "-1", "abc", "1.5", "", "nan", "inf", "99999", str(len(os.sched_getaffinity(0)) + 1)):
            with self.subTest(value=value):
                self.assertIn("--jobs", self.refused("--jobs", value, status=2))

    def test_a_host_tool_missing_from_path_is_refused(self):
        for tool in ("cmake", "ninja", "clang", "clang++", "swiftc"):
            with self.subTest(tool=tool):
                narrow = os.path.join(self.dir, "bin-without-" + tool)
                os.mkdir(narrow)
                for name in ("git", "python3", "env", "sh", "df", "du", "cmake", "ninja", "clang", "clang++", "swiftc"):
                    if name != tool:
                        os.symlink(shutil.which(name, path=self.env["PATH"]), os.path.join(narrow, name))
                error = self.refused(env=dict(self.env, PATH=narrow))
                self.assertIn("not on PATH: %s " % tool, error)

    def test_a_host_without_libuuid_is_refused_before_anything_is_started(self):
        self.put("clang", "1\n")
        error = self.refused()
        self.assertIn("the host lacks the development files of libuuid", error)
        self.assertIn("CMAKE_INCLUDE_PATH and CMAKE_LIBRARY_PATH", error)
        self.assertIn("clang exited with status 1: <stdin>:1:10: fatal error: 'uuid/uuid.h' file not found", error)
        self.assertFalse(os.path.exists(self.build), "a refused start made the build directory")
        os.unlink(os.path.join(self.standin, "clang"))
        self.assertEqual(self.run_to_end()[0], 0)

    def test_a_compiler_that_dies_while_looking_for_libuuid_stops_the_tool_with_status_3(self):
        self.put("clang", "killed\n")
        self.assertIn("cannot look for libuuid: clang was ended by signal 9", self.refused(status=3))

    def test_libuuid_is_looked_for_where_the_builds_cmake_will_look(self):
        env = dict(self.env, CMAKE_INCLUDE_PATH="/inc/one:/inc/two", CMAKE_LIBRARY_PATH="/lib/one",
                   CPATH="/stray", C_INCLUDE_PATH="/stray", LIBRARY_PATH="/stray")
        run = self.tool("--pins", self.pins, env=env)
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        self.assertEqual(self.finish()[0], 0)
        (call,) = self.calls("clang-calls.jsonl")
        argv = call["argv"]
        self.assertEqual(argv[:4], ["-x", "c", "-", "-o"])
        self.assertEqual(argv[5:], ["-I/inc/one", "-I/inc/two", "-L/lib/one", "-luuid"])
        self.assertIn("#include <uuid/uuid.h>", call["stdin"])
        self.assertIn("uuid_generate(", call["stdin"])
        self.assertEqual(call["env"], {"CPATH": None, "C_INCLUDE_PATH": None, "LIBRARY_PATH": None})
        self.assertFalse(os.path.exists(os.path.dirname(argv[4])), "the program of the libuuid check was left behind")
        self.assertEqual(self.calls()[0]["cmake"], ["/inc/one:/inc/two", "/lib/one"])

    def test_without_the_cmake_variables_no_directory_is_added(self):
        env = {k: v for k, v in self.env.items() if k not in ("CMAKE_INCLUDE_PATH", "CMAKE_LIBRARY_PATH")}
        run = self.tool("--pins", self.pins, env=env)
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        self.assertEqual(self.finish()[0], 0)
        (call,) = self.calls("clang-calls.jsonl")
        self.assertEqual(call["argv"][5:], ["-luuid"])

    def test_a_real_clang_finds_a_libuuid_named_by_the_cmake_variables(self):
        clang = shutil.which("clang")
        if clang is None:
            self.skipTest("no clang on PATH: the libuuid check is tried with the stand-in only")
        include, library = os.path.join(self.dir, "include"), os.path.join(self.dir, "lib")
        os.makedirs(os.path.join(include, "uuid"))
        os.mkdir(library)
        with open(os.path.join(include, "uuid", "uuid.h"), "w") as f:
            f.write("typedef unsigned char uuid_t[16];\nvoid uuid_generate(uuid_t out);\n")
        made = subprocess.run((clang, "-shared", "-fPIC", "-x", "c", "-", "-o", os.path.join(library, "libuuid.so")),
                              input="void uuid_generate(unsigned char *out) { out[0] = 0; }\n", capture_output=True, text=True)
        self.assertEqual(made.returncode, 0, made.stderr)
        real = os.path.join(self.dir, "bin-with-clang")
        os.mkdir(real)
        os.symlink(clang, os.path.join(real, "clang"))
        path = real + os.pathsep + self.env["PATH"]
        wrong = os.path.join(self.dir, "wrong")
        os.makedirs(os.path.join(wrong, "uuid"))
        with open(os.path.join(wrong, "uuid", "uuid.h"), "w") as f:
            f.write("#error not the header\n")
        error = self.refused(env=dict(self.env, PATH=path, CMAKE_INCLUDE_PATH=wrong, CMAKE_LIBRARY_PATH=library))
        self.assertIn("the host lacks the development files of libuuid", error)
        self.assertIn("not the header", error)
        run = self.tool("--pins", self.pins, env=dict(self.env, PATH=path, CMAKE_INCLUDE_PATH=include, CMAKE_LIBRARY_PATH=library))
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        self.assertEqual(self.finish()[0], 0)

    def test_a_build_path_that_is_no_directory_is_refused(self):
        elsewhere = os.path.join(self.dir, "elsewhere")
        os.mkdir(elsewhere)
        for make in (lambda: os.symlink(elsewhere, self.build), lambda: open(self.build, "w").close(),
                     lambda: os.mkfifo(self.build)):
            with self.subTest():
                make()
                self.assertIn("%s is not a directory" % self.build, self.refused())
                run = self.tool("--status")
                self.assertEqual(run.returncode, 1, run.stdout + run.stderr)
                self.assertIn("is not a directory", run.stderr)
                self.assertEqual(os.listdir(elsewhere), [])
                os.unlink(self.build)

    def test_a_log_or_lock_that_is_no_regular_file_is_refused(self):
        os.mkdir(self.build)
        target = os.path.join(self.dir, "target")
        open(target, "w").close()
        for name in ("nashi-build.log", "nashi-build.lock"):
            path = os.path.join(self.build, name)
            for kind, make, remove in (("link", lambda: os.symlink(target, path), os.unlink),
                                       ("dangling link", lambda: os.symlink(target + "-absent", path), os.unlink),
                                       ("fifo", lambda: os.mkfifo(path), os.unlink),
                                       ("directory", lambda: os.mkdir(path), os.rmdir)):
                with self.subTest(name=name, kind=kind):
                    make()
                    self.assertIn("%s is not a regular file" % path, self.refused())
                    run = self.tool("--status")
                    self.assertEqual(run.returncode, 1, run.stdout + run.stderr)
                    self.assertIn("is not a regular file", run.stderr)
                    self.assertEqual(os.path.getsize(target), 0)
                    self.assertFalse(os.path.exists(target + "-absent"))
                    remove(path)

    def test_a_log_that_ends_in_other_text_is_interrupted(self):
        os.mkdir(self.build)
        for text in ("", "toolchain/build: start x\n", "toolchain/build: exit 0 after 1 s, build tree 1 bytes: cut",
                     "toolchain/build: exit 0 after 1 s, build tree 1 bytes: ok\nmore\n",
                     "toolchain/build: exit zero after 1 s, build tree 1 bytes: ok\n"):
            with self.subTest(text=text):
                with open(self.log, "w") as f:
                    f.write(text)
                code, line = self.status()
                self.assertEqual(code, 1)
                self.assertIn("interrupted", line)

    def test_status_reads_the_last_exit_line_of_a_long_log(self):
        os.mkdir(self.build)
        for status, code in ((0, 0), (1, 1), (3, 1), (10, 1)):
            with self.subTest(status=status):
                last = "toolchain/build: exit %d after 12 s, build tree unknown bytes: something" % status
                with open(self.log, "w") as f:
                    f.write("toolchain/build: exit 0 after 1 s, build tree 1 bytes: earlier\n" + "x" * 200000 + "\n" + last + "\n")
                self.assertEqual(self.status(), (code, last + "\n"))


if __name__ == "__main__":
    unittest.main()
