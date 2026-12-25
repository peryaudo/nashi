#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of toolchain/build, run by `make check`.

No compiler is built here. Every test runs the tool as a command on a checkout that the real
toolchain/fetch made from fixture repositories; the fixture `swift` repository carries a stand-in
for upstream's `utils/build-script` (STANDIN below) that records how it was called, works through
numbered steps it marks in the build tree, and leaves a stand-in `swiftc`. `df` and `du` on PATH
are stand-ins that answer from files, so that the disk rule is tried at its boundary, and `clang`
is a stand-in that records how the tool looked for libuuid and answers from a file. The patch
series are `git format-patch` files made from commits on the fixture `swift` repository. The
stand-in build also leaves a `clang` and an `lld` under their names in a build tree of LLVM, and
the Objective-C runtime is built by a stand-in as well (OBJC4 below, named with `--objc4`), which
records how it was called, waits while a gate file is there, and leaves an `objcrt.o`. Nothing
here touches the real checkout or the real build tree.

The standard library of the target is built by `cmake` and `ninja` of PATH, which here are one
stand-in (STDLIB below): it records how it was called, and as ninja it waits while a gate file
is there and leaves the files of a standard library. The stand-in `swiftc` records its calls.

`make check` runs this file, and with it the tests of test_target.py, which try the compiler
that the real build left, of test_objc4.py, which build the Objective-C runtime of
ThirdParty/objc4 with the clang of that build and run programs against it, of
test_messengers.py, which assemble the messenger and the forward handler of every architecture
for its own triple, of test_objc_metadata.py, which hold both compilers to the Objective-C metadata that runtime reads,
of test_stdlib.py, which build and run programs against the standard library of the target,
of test_dispatch.py, which build and run a program of the Swift overlay of libdispatch there,
of test_acceptance.py, which give those compilers to the runner of the acceptance tests of M2
and judge test 5, and of test_rebase.py, which try toolchain/rebase on a fixture repository.
"""
import hashlib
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
                ("swift-syntax", "swift-syntax"), ("swift-corelibs-libdispatch", "swift-corelibs-libdispatch"))
DISPATCH = "swift-corelibs-libdispatch"
# The Swift sources of the overlay of libdispatch, as its src/swift/CMakeLists.txt lists them, and the headers
# its CMake installs beside an overlay, stated here and held against the tool.
DISPATCH_SOURCES = ("Block.swift", "Data.swift", "Dispatch.swift", "IO.swift", "Private.swift", "Queue.swift", "Source.swift",
                    "Time.swift", "Wrapper.swift")
DISPATCH_HEADERS = ["dispatch/" + name for name in ("base.h", "block.h", "data.h", "dispatch.h", "group.h", "introspection.h",
                                                    "io.h", "object.h", "once.h", "queue.h", "semaphore.h", "source.h", "time.h")]
DISPATCH_HEADERS += ["os/" + name for name in ("generic_base.h", "generic_unix_base.h", "generic_win_base.h", "object.h")]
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
                                                               "PYTHONDONTWRITEBYTECODE", "SWIFT_REPO_NAME")},
                        "script": os.path.abspath(__file__),
                        "readme": open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "README")).read(),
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
home = os.path.join(tree, "swift-linux-" + os.uname().machine)
named = os.path.join(home, "bin", "swiftc")
kind = plan.get("swiftc", "good")
layout = plan.get("layout")
if os.path.lexists(named):
    os.unlink(named)
swiftc = os.path.join(home, "bin", "swift-frontend") if layout else named
if kind != "none":
    os.makedirs(os.path.dirname(swiftc), exist_ok=True)
    program = {"good": "echo '%s'" % plan["hello"], "kept-fails": "echo '%s'" % plan["hello"], "target-fails": "echo '%s'" % plan["hello"],
               "wrong": "echo 'hello, world'", "silent": "true",
               "crashes": "echo '%s'; exit 3" % plan["hello"]}.get(kind, "true")
    with open(swiftc, "w") as f:
        f.write("#!/bin/sh\n# mark %s\n" % plan.get("mark-swiftc", plan.get("mark", "")))
        # The overlay of libdispatch: the call is recorded (one line, its words ended by NUL), and its outputs are
        # written as the plan of the job says, which this script reads when it runs, so that its own text stays
        # the same from job to job: all of them, none (`fails`), all but one (`lacks-<n>`: -o, the module, the
        # interface, the documentation), or an empty library.
        with open(os.path.join(d, "overlay-plan"), "w") as g:
            g.write("%s %s\n" % (plan.get("overlay", "good"), plan.get("mark", "") or "-"))
        f.write('case " $* " in *" -module-name Dispatch "*)\n'
                '  { printf "%s\\0" "$0" "$(pwd)" "$@"; printf "\\n"; } >> "$STANDIN_DIR/overlay-calls"\n'
                '  read -r overlay mark < "$STANDIN_DIR/overlay-plan"\n'
                '  echo "standin swiftc: overlay $overlay"\n'
                '  if [ "$overlay" = fails ]; then echo "standin swiftc: error in the overlay" >&2; exit 1; fi\n'
                '  out=; module=; interface=; previous=\n'
                '  for word; do case "$previous" in -o) out=$word ;; -emit-module-path) module=$word ;;'
                ' -emit-module-interface-path) interface=$word ;; esac; previous=$word; done\n'
                '  case "$overlay" in lacks-0) ;; empty-library) : > "$out" ;; *) echo "overlay $mark" > "$out"; chmod +x "$out" ;; esac\n'
                '  [ "$overlay" = lacks-1 ] || echo "module $mark" > "$module"\n'
                '  [ "$overlay" = lacks-2 ] || echo "interface $mark" > "$interface"\n'
                '  [ "$overlay" = lacks-3 ] || echo "doc $mark" > "${module%.swiftmodule}.swiftdoc"\n'
                '  exit 0 ;;\nesac\n')
        if kind == "kept-fails":
            f.write('case "$0" in */nashi-kept/*) echo "standin swiftc: error in the copy" >&2; exit 1 ;; esac\n')
        f.write('echo "$0 $*" >> "$STANDIN_DIR/swiftc-calls"\n')
        if kind == "target-fails":
            f.write('case " $* " in *" -target "*) echo "standin swiftc: error for the target" >&2; exit 1 ;; esac\n')
        if kind == "fails":
            f.write("echo 'standin swiftc: error' >&2\nexit 1\n")
        else:
            f.write('grep -q joined "$1" || exit 9\n[ "$2" = -o ] || exit 9\n'
                    'printf \'#!/bin/sh\\n%s\\n\' > "$3"\nchmod +x "$3"\n' % program.replace("'", "'\\''"))
    os.chmod(swiftc, 0o644 if kind == "not-executable" else 0o755)
    if layout:  # as upstream leaves it: swiftc is one of the names of swift-frontend, and lib/swift has links out of it
        clang = os.path.join(tree, "llvm", "lib", "clang", "21")
        shims = os.path.join(home, "lib", "swift", "shims")
        os.makedirs(os.path.join(clang, "include"), exist_ok=True)
        os.makedirs(shims, exist_ok=True)
        for path, text in ((os.path.join(clang, "include", "stddef.h"), "clang %s" % plan.get("mark", "")),
                           (os.path.join(shims, "Shim.h"), "shim %s" % plan.get("mark", "")),
                           (os.path.join(home, "bin", "other-tool"), "another program")):
            with open(path, "w") as f:
                f.write(text + "\n")
        links = [("swift-frontend", named), ("swift-frontend", os.path.join(home, "bin", "swift-autolink-extract")),
                 ("other-tool", os.path.join(home, "bin", "other-name")), (clang, os.path.join(home, "lib", "swift", "clang"))]
        if layout == "dangling":
            links.append((os.path.join(tree, "absent"), os.path.join(home, "lib", "swift", "gone")))
        for target, link in links:
            if os.path.lexists(link):
                os.unlink(link)
            os.symlink(target, link)
# The Blocks runtime, built for the host beside its standard library.
blocks = os.path.join(home, "lib", "swift", "linux", os.uname().machine, "libBlocksRuntime.so")
if os.path.lexists(blocks):
    os.unlink(blocks)
if plan.get("blocks", "good") != "none":
    os.makedirs(os.path.dirname(blocks), exist_ok=True)
    with open(blocks, "w") as f:
        f.write("blocks %s\n" % plan.get("mark-blocks", plan.get("mark", "")))
# libdispatch, built for the host beside it, and where its build states it as a CMake package.
name = "libdispatch-linux-" + os.uname().machine
for kind, path, text in (("dispatch", os.path.join(os.path.dirname(blocks), "libdispatch.so"), "dispatch %s\n"),
                         ("dispatch-package", os.path.join(home, name + "-prefix", "src", name + "-build", "cmake", "modules",
                                                           "dispatchConfig.cmake"), "# the package of libdispatch %s\n")):
    if os.path.lexists(path):
        os.unlink(path)
    if plan.get(kind, "good") != "none":
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text % plan.get("mark-" + kind, plan.get("mark", "")))
# The headers that the build of libdispatch for the host installed.
for header in DISPATCH_HEADERS_LIST:
    path = os.path.join(home, name + "-prefix", "include", header)
    if os.path.lexists(path):
        os.unlink(path)
    if plan.get("dispatch-headers", "good") != "lacks-" + header:
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write("header %s %s\n" % (header, plan.get("mark", "")))
# LLVM as upstream leaves it: clang and lld are each one file under several names.
llvm = os.path.join(tree, "llvm-linux-" + os.uname().machine)
os.makedirs(os.path.join(llvm, "bin"), exist_ok=True)
os.makedirs(os.path.join(llvm, "lib", "clang", "21", "include"), exist_ok=True)
with open(os.path.join(llvm, "lib", "clang", "21", "include", "stdarg.h"), "w") as f:
    f.write("resource %s\n" % plan.get("mark", ""))
for program, names in (("clang-21", ("clang", "clang++")), ("lld", ("ld.lld",))):
    for name in (program,) + names:
        if os.path.lexists(os.path.join(llvm, "bin", name)):
            os.unlink(os.path.join(llvm, "bin", name))
    if plan.get(program, "good") == "none":
        continue
    with open(os.path.join(llvm, "bin", program), "w") as f:
        f.write("#!/bin/sh\n# %s %s\n" % (program, plan.get("mark-" + program, plan.get("mark", ""))))
    os.chmod(os.path.join(llvm, "bin", program), 0o755)
    for name in names:
        os.symlink(program, os.path.join(llvm, "bin", name))
sys.stdout.write(plan.get("tail", ""))
sys.stdout.flush()
sys.exit(plan.get("exit", 0))
'''

STANDIN = STANDIN.replace("DISPATCH_HEADERS_LIST", repr(DISPATCH_HEADERS))

OBJC4 = r'''#!/usr/bin/env python3
import json, os, signal, subprocess, sys, time
d = os.environ["STANDIN_DIR"]
with open(os.path.join(d, "plan.json")) as f:
    plan = json.load(f)
argv = sys.argv[1:]
limits = {}
with open("/proc/self/cgroup") as f:
    group = f.read().strip().split("::", 1)[-1]
for name in ("memory.max", "cpu.max"):
    try:
        with open("/sys/fs/cgroup" + group + "/" + name) as f:
            limits[name] = f.read().strip()
    except OSError:
        limits[name] = None
child = subprocess.Popen(["sleep", "300"]).pid if plan.get("runtime-child") else None
with open("nashi-build.lock") as f:
    job = int(f.read())
with open(os.path.join(d, "runtime-calls.jsonl"), "a") as f:
    f.write(json.dumps({"argv": argv, "cwd": os.getcwd(), "pid": os.getpid(), "child": child, "session": os.getsid(0),
                        "job": job, "job-session": os.getsid(job), "limits": limits}) + "\n")
kind = plan.get("runtime", "good")
print("standin runtime: %s" % kind, flush=True)
if kind == "fails":
    sys.exit(1)
if os.path.exists(os.path.join(d, "runtime-gate")):
    open(os.path.join(d, "runtime-waiting"), "w").close()
    while os.path.exists(os.path.join(d, "runtime-gate")):
        time.sleep(0.02)
if kind == "stops-the-job":  # the signal arrives while this build ends by itself, with what it was to leave
    os.kill(job, signal.SIGTERM)
lib = os.path.join(argv[argv.index("--out") + 1], "lib")
os.makedirs(lib, exist_ok=True)
target = os.path.join(lib, "objcrt.o")
if os.path.isdir(target):
    os.rmdir(target)
elif os.path.lexists(target):
    os.unlink(target)
if kind == "directory":
    os.mkdir(target)
elif kind != "none":
    with open(target, "w") as f:
        f.write("" if kind == "empty" else "objcrt %s\n" % plan.get("mark-objcrt", plan.get("mark", "")))
for name in ("libobjc.so", "libobjc.so.A"):
    if os.path.lexists(os.path.join(lib, name)):
        os.unlink(os.path.join(lib, name))
if plan.get("libobjc", "good") != "none":  # as the real build leaves it: the library under its soname, and a link
    with open(os.path.join(lib, "libobjc.so.A"), "w") as f:
        f.write("libobjc %s\n" % plan.get("mark-libobjc", plan.get("mark", "")))
    os.symlink("libobjc.so.A", os.path.join(lib, "libobjc.so"))
'''

# cmake and ninja on PATH: the two steps that build the standard library of the target. Each
# records how it was called; ninja waits while a gate file is there and leaves the library. It
# writes every file again, unless the plan has `stdlib-keeps`: then a file that is there stays.
STDLIB = r'''#!/usr/bin/env python3
import json, os, signal, subprocess, sys, time
d = os.environ["STANDIN_DIR"]
with open(os.path.join(d, "plan.json")) as f:
    plan = json.load(f)
argv, name = sys.argv[1:], os.path.basename(sys.argv[0])
limits = {}
with open("/proc/self/cgroup") as f:
    group = f.read().strip().split("::", 1)[-1]
for limit in ("memory.max", "cpu.max"):
    try:
        with open("/sys/fs/cgroup" + group + "/" + limit) as f:
            limits[limit] = f.read().strip()
    except OSError:
        limits[limit] = None
child = subprocess.Popen(["sleep", "300"]).pid if plan.get("stdlib-child") == name else None
with open("nashi-build.lock") as f:
    job = int(f.read())
with open(os.path.join(d, "stdlib-calls.jsonl"), "a") as f:
    f.write(json.dumps({"name": name, "argv": argv, "cwd": os.getcwd(), "pid": os.getpid(), "child": child, "session": os.getsid(0),
                        "job-session": os.getsid(job), "limits": limits,
                        "bytecode": os.environ.get("PYTHONDONTWRITEBYTECODE")}) + "\n")
kind = plan.get("stdlib", "good")
print("standin %s: %s" % (name, kind), flush=True)
if kind == name + "-fails":
    sys.exit(1)
if name == "cmake":
    tree = argv[argv.index("-B") + 1]
    os.makedirs(tree, exist_ok=True)
    with open(os.path.join(tree, "CMakeCache.txt"), "w") as f:
        f.write("CMAKE_HOME_DIRECTORY:INTERNAL=%s\n" % argv[argv.index("-S") + 1])
    sys.exit(0)
if os.path.exists(os.path.join(d, "stdlib-gate")):
    open(os.path.join(d, "stdlib-waiting"), "w").close()
    while os.path.exists(os.path.join(d, "stdlib-gate")):
        time.sleep(0.02)
if kind == "stops-the-job":
    os.kill(job, signal.SIGTERM)
home = os.path.join(argv[argv.index("-C") + 1], "lib", "swift", "nashi")
arch, triple = os.uname().machine, os.uname().machine + "-nashi-linux-gnu"
files = []
for module in ("Swift", "SwiftOnoneSupport", "_Builtin_float", "Glibc", "_Concurrency", "_StringProcessing", "_RegexParser",
               "RegexBuilder", "Synchronization", "Observation"):
    library = "libswift%s.so" % ("Core" if module == "Swift" else module)
    files += ["%s.swiftmodule/%s.swiftmodule" % (module, triple), library, arch + "/" + library]
files += [arch + "/swiftrt.o", arch + "/glibc.modulemap", arch + "/SwiftGlibc.h"]
files += plan.get("stdlib-more", [])
for index, file in enumerate(files):
    path = os.path.join(home, file)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if os.path.lexists(path):
        if plan.get("stdlib-keeps"):  # as ninja leaves an output when no file that it follows has changed
            continue
        os.unlink(path)
    if kind == "lacks-%d" % index:
        continue
    with open(path, "w") as f:
        f.write("" if kind == "empty-%d" % index else "%s %s\n" % (file, plan.get("mark-stdlib", plan.get("mark", ""))))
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
# The modules of the standard library of the target, stated here and held against the tool.
MODULES = ("Swift", "SwiftOnoneSupport", "_Builtin_float", "Glibc", "_Concurrency", "_StringProcessing", "_RegexParser",
           "RegexBuilder", "Synchronization", "Observation")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import test_acceptance  # noqa: E402
import test_dispatch  # noqa: E402
import test_rebase  # noqa: E402
import test_objc4  # noqa: E402
import test_messengers  # noqa: E402
import test_objc_metadata  # noqa: E402
import test_stdlib  # noqa: E402
import test_target  # noqa: E402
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
                with open(os.path.join(work, "KEPT"), "w") as f:
                    f.write("no patch touches this file\n")
            if name == DISPATCH:  # what the overlay is built from: its sources, its shims, the module map of the headers
                for path in (["src/swift/" + source for source in DISPATCH_SOURCES]
                             + ["src/swift/shims/module.modulemap", "dispatch/generic/module.modulemap"]):
                    os.makedirs(os.path.dirname(os.path.join(work, path)), exist_ok=True)
                    with open(os.path.join(work, path), "w") as f:
                        f.write("%s at the pin\n" % path)
            real_git("add", "-A", cwd=work)
            real_git("commit", "-q", "-m", "fixture", cwd=work)
            real_git("tag", RELEASE, cwd=work)
            bare = os.path.join(mirror, "swiftlang", remote + ".git")
            os.makedirs(os.path.dirname(bare), exist_ok=True)
            real_git("clone", "-q", "--bare", work, bare)
            if name == "swift":
                cls.make_patches(work)
            if name == DISPATCH:
                cls.make_dispatch_patches(work)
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
        for name, text in (("df", FAKE_DF), ("du", FAKE_DU), ("clang", FAKE_CLANG), ("cmake", STDLIB), ("ninja", STDLIB)) + tuple(
                (tool, "#!/bin/sh\nexit 0\n") for tool in ("clang++", "swiftc")):
            with open(os.path.join(cls.bin, name), "w") as f:
                f.write(text)
            os.chmod(os.path.join(cls.bin, name), 0o755)
        cls.objc4_standin = os.path.join(cls.base, "objc4-build")
        with open(cls.objc4_standin, "w") as f:
            f.write(OBJC4)
        os.chmod(cls.objc4_standin, 0o755)

    @classmethod
    def make_patches(cls, work):
        """The pool of patch files, cls.pool[<series>] = [paths in order], from commits on the fixture swift.

        `two`: README gains the line `one`, then that line becomes `one two`. `three`: the same and a
        new file NEW. `solo`: README gains `solo`. `second-alone`: the second patch of `two` as a
        series of its own, which does not apply to the pinned commit.
        """
        def commit(subject, readme=None, new=None):
            if readme is not None:
                with open(os.path.join(work, "README"), "w") as f:
                    f.write(readme)
            if new is not None:
                with open(os.path.join(work, "NEW"), "w") as f:
                    f.write(new)
            real_git("add", "README", *(["NEW"] if new is not None else []), cwd=work)
            real_git("commit", "-q", "-m", subject + "\n\nThe one purpose of this change.", cwd=work)

        def export(series, *range_):
            out = os.path.join(cls.base, "pool", series)
            real_git("format-patch", "-q", "--zero-commit", "--no-signature", "-o", out, *range_, cwd=work)
            cls.pool[series] = [os.path.join(out, name) for name in sorted(os.listdir(out))]

        cls.pool = {}
        commit("fixture: add the line one", readme="swift\none\n")
        commit("fixture: make it one two", readme="swift\none two\n")
        export("two", RELEASE + "..HEAD")
        export("second-alone", "-1", "HEAD")
        commit("fixture: add the file NEW", new="new\n")
        export("three", RELEASE + "..HEAD")
        real_git("checkout", "-q", "--detach", RELEASE, cwd=work)
        commit("fixture: add the line solo", readme="swift\nsolo\n")
        export("solo", "-1", "HEAD")
        real_git("checkout", "-q", "--detach", RELEASE, cwd=work)
        cls.patches = os.path.join(cls.base, "patches")
        os.makedirs(os.path.join(cls.patches, "swift"))
        for path in cls.pool["two"]:
            shutil.copy(path, os.path.join(cls.patches, "swift"))

    @classmethod
    def make_dispatch_patches(cls, work):
        """The series of libdispatch of the fixture: one patch, which changes the module map of the headers."""
        with open(os.path.join(work, "dispatch", "generic", "module.modulemap"), "w") as f:
            f.write("dispatch/generic/module.modulemap as patched\n")
        real_git("commit", "-q", "-m", "fixture: patch the module map\n\nThe one purpose of this change.",
                 "--", "dispatch/generic/module.modulemap", cwd=work)
        out = os.path.join(cls.patches, DISPATCH)
        real_git("format-patch", "-q", "--zero-commit", "--no-signature", "-o", out, RELEASE + "..HEAD", cwd=work)
        real_git("checkout", "-q", "--detach", RELEASE, cwd=work)

    @classmethod
    def tearDownClass(cls):
        shutil.rmtree(cls.base, ignore_errors=True)

    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="case-", dir=self.base)
        self.root = os.path.join(self.dir, "toolchain")
        shutil.copytree(self.template, self.root, symlinks=True)
        self.build = os.path.join(self.root, "build")
        self.log = os.path.join(self.build, "nashi-build.log")
        self.copy = os.path.join(self.root, "swift-nashi")
        self.series = self.patches
        self.objc4 = self.objc4_standin
        self.standin = os.path.join(self.dir, "standin")
        os.mkdir(self.standin)
        self.env = dict(os.environ, NASHI_TOOLCHAIN_DIR=self.root, STANDIN_DIR=self.standin,
                        PATH=self.bin + os.pathsep + os.environ["PATH"])
        self.plan()
        self.df(1000 * GIB, 500 * GIB)
        self.pids = []
        self.addCleanup(self.reap)

    def reap(self):
        for call in self.calls() + self.calls("runtime-calls.jsonl") + self.calls("stdlib-calls.jsonl"):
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

    def sources(self):
        """The options that name the fixtures of this test in place of what the tool takes by default."""
        return ("--pins", self.pins, "--patches", self.series, "--objc4", self.objc4)

    def tool(self, *args, env=None):
        return subprocess.run((TOOL,) + args, env=env or self.env, capture_output=True, text=True, timeout=60,
                              stdin=subprocess.DEVNULL)

    def start(self, *args):
        """Start a job that must be accepted; its pid."""
        run = self.tool(*self.sources(), *args)
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        match = re.match(r"toolchain/build: started, pid ([0-9]+), ([0-9]+) compile jobs; log (\S+)\n\Z", run.stdout)
        self.assertIsNotNone(match, run.stdout)
        self.assertEqual(match.group(3), self.log)
        self.pids.append(int(match.group(1)))
        return int(match.group(1))

    def refused(self, *args, status=1, env=None):
        """Try to start a job that must not be accepted; what the tool wrote."""
        before = len(self.calls())
        run = self.tool(*self.sources(), *args, env=env)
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
        self.assertEqual(text, "built %s; the hello-world ran, and ran for %s-nashi-linux-gnu" % (compiler, platform.machine()))
        lines = self.log_lines()
        self.assertRegex(lines[0], r"\Atoolchain/build: start [0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z pid [0-9]+ jobs [0-9]+: "
                         + re.escape(os.path.join(self.root, "swift-nashi", "utils", "build-script")) + " ")
        self.assertEqual(lines[1:3], ["standin: step 1 done", "standin: step 2 done"])
        self.assertEqual(self.exit_line()[1], "4096")
        with open(os.path.join(self.build, "nashi-hello", "hello.swift")) as f:
            self.assertIn("print(", f.read())

    def test_without_assertions_the_compiler_is_built_beside_the_other_in_a_tree_of_its_own(self):
        other = os.path.join(self.root, "build-noassert")
        run = self.tool(*self.sources(), "--without-assertions")
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        self.wait(lambda: self.tool("--status", "--without-assertions").returncode != 4, "the job to end")
        done = self.tool("--status", "--without-assertions")
        self.assertEqual(done.returncode, 0, done.stdout + done.stderr)
        (call,) = self.calls()
        self.assertIn("--no-assertions", call["argv"])
        self.assertNotIn("--assertions", call["argv"])
        self.assertEqual(call["env"]["SWIFT_BUILD_ROOT"], other)
        cmake = [c["argv"] for c in self.calls("stdlib-calls.jsonl") if "-DLLVM_ENABLE_ASSERTIONS=FALSE" in c["argv"]]
        self.assertEqual(len(cmake), 1, self.calls("stdlib-calls.jsonl"))
        self.assertTrue(os.path.isfile(os.path.join(other, "nashi-built.json")))
        self.assertFalse(os.path.exists(os.path.join(self.build, "nashi-built.json")))

    def test_a_work_step_is_usable_only_with_both_compilers_of_the_same_sources(self):
        def refused(part):
            done = self.tool("--work-usable")
            self.assertEqual(done.returncode, 1, done.stdout + done.stderr)
            self.assertIn(part, done.stderr)

        status, text = self.run_to_end()
        self.assertEqual(status, 0, text)
        refused("build-noassert")
        self.assertEqual(self.tool(*self.sources(), "--without-assertions").returncode, 0)
        self.wait(lambda: self.tool("--status", "--without-assertions").returncode != 4, "the job to end")
        done = self.tool("--work-usable")
        self.assertEqual((done.returncode, done.stdout, done.stderr), (0, "", ""))
        path = os.path.join(self.root, "build-noassert", "nashi-built.json")
        with open(path) as f:
            record = json.load(f)
        record["sources"] = {"swift": "other"}
        with open(path, "w") as f:
            json.dump(record, f)
        refused("other sources")

    def test_a_job_is_refused_while_a_job_of_the_other_kind_holds_the_patched_copies(self):
        lock = os.open(os.path.join(self.root, "nashi-copies.lock"), os.O_RDWR | os.O_CREAT, 0o644)
        self.addCleanup(os.close, lock)
        self.assertTrue(TOOL_MODULE.take_lock(lock))
        self.assertIn("other kind", self.refused("--without-assertions"))

    def test_the_build_is_upstreams_script_with_a_job_for_each_core_and_one_link_job(self):
        status, text = self.run_to_end()
        self.assertEqual(status, 0, text)
        (call,) = self.calls()
        argv = call["argv"]
        jobs = len(os.sched_getaffinity(0))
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
                                       "PYTHONDONTWRITEBYTECODE": "1", "SWIFT_REPO_NAME": "swift-nashi"})
        self.assertIn("jobs %d: " % jobs, self.log_lines()[0])

    def test_jobs_option_sets_the_compile_jobs(self):
        status, text = self.run_to_end("--jobs", "1")
        self.assertEqual(status, 0, text)
        argv = self.calls()[0]["argv"]
        self.assertEqual(argv[argv.index("--jobs") + 1], "1")

    def test_the_build_runs_in_a_cgroup_that_bounds_memory(self):
        if not scope_available():
            self.skipTest("no systemd user scope on this machine: harness/limited falls back to ulimit")
        status, text = self.run_to_end("--jobs", "1")
        self.assertEqual(status, 0, text)
        limits = self.calls()[0]["limits"]
        with open("/proc/meminfo") as f:
            memory = int(re.search(r"MemTotal:\s+([0-9]+) kB", f.read()).group(1)) * 1024
        self.assertRegex(limits["memory.max"] or "", r"\A[0-9]+\Z")
        self.assertLessEqual(int(limits["memory.max"]), memory * 9 // 10)
        self.assertGreater(int(limits["memory.max"]), 0)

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
                     ("--jobs",), ("--pins",), ("--status", "--patches", self.patches), ("--patches",),
                     ("--status", "--objc4", self.objc4), ("--objc4",)):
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

    def test_the_estimate_covers_the_tree_with_the_two_kept_copies_it_can_hold(self):
        self.assertGreaterEqual(TREE_BYTES, 7918170112 + 2 * 503472128)  # toolchain/README.md, "Measured"

    def test_the_estimate_covers_the_tree_with_two_kept_copies_that_hold_the_clang_of_the_target(self):
        self.assertGreaterEqual(TREE_BYTES, 7918170112 + 2 * 812150784)  # toolchain/README.md, "Measured"

    def test_the_estimate_covers_the_tree_with_the_standard_library_of_the_target(self):
        # Measured after the first job that built it: the trees, two kept copies, the build of the library.
        self.assertGreaterEqual(TREE_BYTES, 9767489536)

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
        self.assertIn("the hello-world ran, and ran for %s-nashi-linux-gnu; cannot measure the build tree" % platform.machine(), text)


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
        run = self.tool(*self.sources(), env=env)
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
        run = self.tool(*self.sources(), env=env)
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
        run = self.tool(*self.sources(), env=dict(self.env, PATH=path, CMAKE_INCLUDE_PATH=include, CMAKE_LIBRARY_PATH=library))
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


class Patches(Case):
    """The patch series: what is built is the pinned commit with toolchain/patches applied in order."""

    def use(self, *paths, names=None):
        """Make a patch directory of this test whose swift series is `paths`; its swift directory."""
        self.series = os.path.join(self.dir, "patches-%d" % len(os.listdir(self.dir)))
        swift = os.path.join(self.series, "swift")
        os.makedirs(swift)
        shutil.copytree(os.path.join(self.patches, DISPATCH), os.path.join(self.series, DISPATCH))
        for index, path in enumerate(paths):
            shutil.copy(path, os.path.join(swift, names[index] if names else os.path.basename(path)))
        return swift

    def readme(self):
        with open(os.path.join(self.copy, "README")) as f:
            return f.read()

    def record(self):
        with open(os.path.join(self.copy, ".git", "nashi-series.json")) as f:
            return json.load(f)

    def dispatch_record(self):
        with open(os.path.join(self.root, DISPATCH + "-nashi", ".git", "nashi-series.json")) as f:
            return json.load(f)

    def fetch_check(self):
        run = subprocess.run((FETCH, "--check", "--pins", self.pins), env=self.env, capture_output=True, text=True)
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)

    def digest(self, path):
        with open(path, "rb") as f:
            return hashlib.sha256(f.read()).hexdigest()

    def test_the_build_runs_from_a_copy_with_the_series_applied_and_the_checkout_stays_at_its_pins(self):
        status, text = self.run_to_end()
        self.assertEqual(status, 0, text)
        (call,) = self.calls()
        self.assertEqual(call["script"], os.path.join(self.copy, "utils", "build-script"))
        self.assertEqual(call["readme"], "swift\none two\n")
        self.assertEqual(call["env"]["SWIFT_REPO_NAME"], "swift-nashi")
        self.assertEqual(call["env"]["SWIFT_SOURCE_ROOT"], self.root)
        with open(os.path.join(self.root, "swift", "README")) as f:
            self.assertEqual(f.read(), "swift\n")
        self.fetch_check()
        base = real_git("rev-parse", "HEAD", cwd=os.path.join(self.root, "swift"))
        record = self.record()
        self.assertEqual(record, {"schema": 1, "repository": "swift", "base": base, "head": real_git("rev-parse", "HEAD", cwd=self.copy),
                                  "patches": [{"name": os.path.basename(p), "sha256": self.digest(p)} for p in self.pool["two"]]})
        self.assertEqual(real_git("rev-list", "--count", base + "..HEAD", cwd=self.copy), "2")
        self.assertEqual(real_git("log", "--format=%s", base + "..HEAD", cwd=self.copy).split("\n"),
                         ["fixture: make it one two", "fixture: add the line one"])
        self.assertEqual(real_git("status", "--porcelain", "--untracked-files=all", cwd=self.copy), "")

    def test_the_patches_are_applied_in_the_order_of_their_numbers(self):
        self.use(*self.pool["three"])
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertEqual(self.readme(), "swift\none two\n")
        with open(os.path.join(self.copy, "NEW")) as f:
            self.assertEqual(f.read(), "new\n")
        self.assertEqual([p["name"] for p in self.record()["patches"]], [os.path.basename(p) for p in self.pool["three"]])

    def test_the_same_series_twice_gives_the_same_commit(self):
        self.assertEqual(self.run_to_end()[0], 0)
        first = self.record()["head"]
        shutil.rmtree(self.copy)
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertEqual(self.record()["head"], first)

    def test_a_second_start_with_the_same_series_uses_the_copy_as_it_is(self):
        self.assertEqual(self.run_to_end()[0], 0)
        before = {name: os.stat(os.path.join(self.copy, name)).st_mtime_ns for name in ("README", "KEPT", ".git/nashi-series.json")}
        inode = os.stat(self.copy).st_ino
        head = real_git("rev-parse", "HEAD", cwd=self.copy)
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertEqual({name: os.stat(os.path.join(self.copy, name)).st_mtime_ns for name in before}, before)
        self.assertEqual(os.stat(self.copy).st_ino, inode)
        self.assertEqual(real_git("rev-parse", "HEAD", cwd=self.copy), head)

    def test_a_changed_series_is_applied_again_and_files_it_does_not_touch_keep_their_times(self):
        self.assertEqual(self.run_to_end()[0], 0)
        kept = os.stat(os.path.join(self.copy, "KEPT")).st_mtime_ns
        for series, readme, new in (("three", "swift\none two\n", True), ("solo", "swift\nsolo\n", False), ("two", "swift\none two\n", False)):
            with self.subTest(series=series):
                self.use(*self.pool[series])
                self.assertEqual(self.run_to_end()[0], 0)
                self.assertEqual(self.readme(), readme)
                self.assertEqual(self.calls()[-1]["readme"], readme)
                self.assertEqual(os.path.exists(os.path.join(self.copy, "NEW")), new)
                self.assertEqual([p["name"] for p in self.record()["patches"]], [os.path.basename(p) for p in self.pool[series]])
                self.assertEqual(os.stat(os.path.join(self.copy, "KEPT")).st_mtime_ns, kept)
                self.assertEqual(real_git("status", "--porcelain", "--untracked-files=all", cwd=self.copy), "")

    def test_a_patch_with_the_same_name_and_other_content_is_another_series(self):
        self.assertEqual(self.run_to_end()[0], 0)
        name = os.path.basename(self.pool["two"][0])
        swift = self.use(self.pool["solo"][0], names=[name])
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertEqual(self.readme(), "swift\nsolo\n")
        self.assertEqual(self.record()["patches"], [{"name": name, "sha256": self.digest(os.path.join(swift, name))}])

    def test_a_patch_that_does_not_apply_is_refused_by_name_and_a_corrected_series_then_builds(self):
        self.use(*self.pool["second-alone"])
        error = self.refused()
        self.assertIn("the patch %s does not apply to swift" % os.path.join(self.series, "swift", os.path.basename(self.pool["second-alone"][0])), error)
        self.assertEqual(self.readme(), "swift\n")
        self.assertFalse(os.path.exists(os.path.join(self.copy, ".git", "nashi-series.json")))
        self.assertFalse(os.path.exists(os.path.join(self.copy, ".git", "rebase-apply")))
        self.assertFalse(os.path.exists(self.log), "a job was started")
        self.assertEqual(self.status()[0], 1)
        self.use(*self.pool["two"])
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertEqual(self.readme(), "swift\none two\n")

    def test_a_series_whose_later_patch_does_not_apply_leaves_no_record(self):
        self.assertEqual(self.run_to_end()[0], 0)
        first, second = self.pool["two"]
        # 1/2 of `two` followed by 2/2 made of `solo`'s change: the second cannot apply after the first.
        with open(self.pool["solo"][0]) as f:
            text = f.read().replace("Subject: [PATCH] ", "Subject: [PATCH 2/2] ")
        swift = self.use(first)
        with open(os.path.join(swift, "0002-solo.patch"), "w") as f:
            f.write(text)
        error = self.refused()
        self.assertIn("0002-solo.patch does not apply to swift", error)
        self.assertFalse(os.path.exists(os.path.join(self.copy, ".git", "nashi-series.json")))
        self.assertEqual(self.readme(), "swift\none\n")
        self.series = self.patches
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertEqual(self.readme(), "swift\none two\n")

    def test_a_copy_someone_changed_is_refused_and_left_as_it_is(self):
        def edit():
            with open(os.path.join(self.copy, "README"), "a") as f:
                f.write("by hand\n")

        def add():
            with open(os.path.join(self.copy, "by-hand"), "w") as f:
                f.write("x\n")

        def commit():
            edit()
            real_git("commit", "-q", "-m", "by hand", "--", "README", cwd=self.copy)

        for change, message in ((edit, "1 changed or untracked path that the patch series did not make (M README)"),
                                (add, "1 changed or untracked path that the patch series did not make (?? by-hand)"),
                                (commit, "not at ")):
            with self.subTest(change=change.__name__):
                shutil.rmtree(self.copy, ignore_errors=True)
                self.series = self.patches
                self.assertEqual(self.run_to_end()[0], 0)
                change()
                head = real_git("rev-parse", "HEAD", cwd=self.copy)
                self.assertIn(message, self.refused())
                kept = {edit: lambda: self.readme(), add: lambda: " ".join(os.listdir(self.copy)),
                        commit: lambda: real_git("log", "-1", "--format=%s", cwd=self.copy)}[change]
                self.assertRegex(kept(), "by.hand")
                self.assertEqual(real_git("rev-parse", "HEAD", cwd=self.copy), head)
                # Nor is a changed copy taken back when the series changes as well.
                self.use(*self.pool["solo"])
                self.assertIn(message, self.refused())
                self.assertNotIn("solo", self.readme())
                self.assertRegex(kept(), "by.hand")
                self.assertEqual(real_git("rev-parse", "HEAD", cwd=self.copy), head)
                self.assertEqual([p["name"] for p in self.record()["patches"]], [os.path.basename(p) for p in self.pool["two"]])

    def test_a_copy_without_its_record_is_made_again_from_the_pinned_commit(self):
        self.assertEqual(self.run_to_end()[0], 0)
        for damage in ("removed", "garbage", "a list", "another base", "no commit"):
            with self.subTest(damage=damage):
                stamp = os.path.join(self.copy, ".git", "nashi-series.json")
                record = self.record()
                if damage == "removed":
                    os.unlink(stamp)
                else:
                    with open(stamp, "w") as f:
                        f.write({"garbage": "{", "a list": "[]", "no commit": json.dumps(dict(record, head=None)),
                                 "another base": json.dumps(dict(record, base="0" * 40))}[damage])
                self.assertEqual(self.run_to_end()[0], 0)
                self.assertEqual(self.record(), record)
                self.assertEqual(self.readme(), "swift\none two\n")
                self.assertEqual(real_git("rev-list", "--count", record["base"] + "..HEAD", cwd=self.copy), "2")

    def test_what_a_start_that_was_cut_off_left_is_cleared(self):
        os.makedirs(os.path.join(self.root, "swift-nashi.new", "half"))
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertFalse(os.path.exists(os.path.join(self.root, "swift-nashi.new")))
        self.assertEqual(self.readme(), "swift\none two\n")
        # Cut off inside `git am`: the second patch of this series stops it, and the state is left behind.
        os.unlink(os.path.join(self.copy, ".git", "nashi-series.json"))
        real_git("checkout", "-q", "--detach", self.record_base(), cwd=self.copy)
        stopped = subprocess.run((REAL_GIT, "-c", "user.name=t", "-c", "user.email=t@example.invalid", "am", "-q",
                                  self.pool["two"][0], self.pool["solo"][0]), cwd=self.copy, capture_output=True)
        self.assertNotEqual(stopped.returncode, 0)
        self.assertTrue(os.path.exists(os.path.join(self.copy, ".git", "rebase-apply")))
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertFalse(os.path.exists(os.path.join(self.copy, ".git", "rebase-apply")))
        self.assertEqual(self.readme(), "swift\none two\n")
        self.assertEqual(len(self.record()["patches"]), 2)

    def record_base(self):
        return real_git("rev-parse", "HEAD", cwd=os.path.join(self.root, "swift"))

    def test_a_copy_path_that_is_no_directory_is_refused(self):
        for make in ("file", "link", "dangling", "fifo"):
            for name in ("swift-nashi", "swift-nashi.new"):
                with self.subTest(make=make, name=name):
                    path = os.path.join(self.root, name)
                    elsewhere = os.path.join(self.dir, "elsewhere-%s-%s" % (make, name))
                    if make == "file":
                        open(path, "w").close()
                    elif make == "link":
                        os.mkdir(elsewhere)
                        os.symlink(elsewhere, path)
                    elif make == "dangling":
                        os.symlink(elsewhere, path)
                    else:
                        os.mkfifo(path)
                    self.assertIn("%s is not a directory; move it away" % path, self.refused())
                    self.assertTrue(os.path.lexists(path))
                    if make == "link":
                        self.assertEqual(os.listdir(elsewhere), [])
                    os.unlink(path)

    def test_a_copy_of_another_pin_is_refused(self):
        other = os.path.join(self.dir, "other")
        os.mkdir(other)
        real_git("init", "-q", other)
        with open(os.path.join(other, "README"), "w") as f:
            f.write("another history\n")
        real_git("add", "README", cwd=other)
        real_git("commit", "-q", "-m", "other", cwd=other)
        os.rename(other, self.copy)
        self.assertIn("was made from another pin and lacks commit %s" % self.record_base(), self.refused())
        self.assertEqual(self.readme(), "another history\n")

    def test_a_patch_directory_that_is_not_one_series_per_repository_is_refused(self):
        first, second = self.pool["two"]
        one, two = os.path.basename(first), os.path.basename(second)

        def missing(swift):
            shutil.rmtree(self.series)

        def no_series(swift):
            os.rmdir(swift)

        def empty(swift):
            pass

        def a_file(swift):
            os.rmdir(swift)
            open(swift, "w").close()

        def linked_series(swift):
            os.rmdir(swift)
            os.symlink(os.path.join(self.patches, "swift"), swift)

        def linked_directory(swift):
            shutil.rmtree(self.series)
            os.symlink(self.patches, self.series)

        def other_repository(swift):
            self.fill(swift, first, second)
            os.mkdir(os.path.join(self.series, "llvm-project"))

        def stray_file(swift):
            self.fill(swift, first, second)
            open(os.path.join(self.series, "README.md"), "w").close()

        def hidden_top(swift):
            self.fill(swift, first, second)
            open(os.path.join(self.series, ".hidden"), "w").close()

        def other_case(swift):
            os.rename(swift, os.path.join(self.series, "Swift"))

        def hidden(swift):
            self.fill(swift, first, second)
            open(os.path.join(swift, ".0003-hidden.patch"), "w").close()

        def not_a_patch_name(swift):
            self.fill(swift, first, second)
            open(os.path.join(swift, "notes.txt"), "w").close()

        def suffix_case(swift):
            self.fill(swift, first)
            shutil.copy(second, os.path.join(swift, two[:-len(".patch")] + ".PATCH"))

        def gap(swift):
            self.fill(swift, first)
            shutil.copy(second, os.path.join(swift, "0003" + two[4:]))

        def from_two(swift):
            shutil.copy(second, os.path.join(swift, two))

        def twice(swift):
            self.fill(swift, first, second)
            shutil.copy(first, os.path.join(swift, "0001-again.patch"))

        def short_number(swift):
            shutil.copy(self.pool["solo"][0], os.path.join(swift, "1-solo.patch"))

        def link(swift):
            self.fill(swift, first)
            os.symlink(second, os.path.join(swift, two))

        def fifo(swift):
            self.fill(swift, first)
            os.mkfifo(os.path.join(swift, two))

        def directory(swift):
            self.fill(swift, first)
            os.mkdir(os.path.join(swift, two))

        def too_large(swift):
            self.fill(swift, first)
            with open(second) as f, open(os.path.join(swift, two), "w") as out:
                out.write(f.read() + " \n" * (1 << 19) + " ")

        def not_a_mail(swift):
            self.fill(swift, first)
            with open(os.path.join(swift, two), "w") as f:
                f.write(real_git("diff", self.record_base(), cwd=self.template + "/swift") or "diff --git a/README b/README\n")

        def wrong_place(swift):
            shutil.copy(second, os.path.join(swift, one))
            shutil.copy(first, os.path.join(swift, two))

        def wrong_count(swift):
            self.fill(swift, *self.pool["three"][:2])

        def bare_subject_in_a_series(swift):
            self.fill(swift, first)
            shutil.copy(self.pool["solo"][0], os.path.join(swift, "0002-solo.patch"))

        def no_message(swift):
            with open(self.pool["solo"][0]) as f:
                text = f.read()
            self.assertIn("\n\nThe one purpose of this change.\n", text)
            with open(os.path.join(swift, "0001-solo.patch"), "w") as f:
                f.write(text.replace("\n\nThe one purpose of this change.\n", "\n\n"))

        def no_change(swift):
            with open(self.pool["solo"][0]) as f:
                text = f.read()
            with open(os.path.join(swift, "0001-solo.patch"), "w") as f:
                f.write(text[:text.index("\ndiff --git ")] + "\n")

        def empty_file(swift):
            open(os.path.join(swift, "0001-empty.patch"), "w").close()

        cases = ((missing, "there is no patch directory at"), (no_series, "there is no patch series of swift at"),
                 (empty, "holds no patch"), (a_file, "is not a directory"), (linked_series, "is not a directory"),
                 (linked_directory, "is not a directory"), (other_repository, "llvm-project: only the patches of swift and swift-corelibs-libdispatch can be built"),
                 (stray_file, "README.md: only the patches of swift and swift-corelibs-libdispatch can be built"),
                 (hidden_top, ".hidden: only the patches of swift and swift-corelibs-libdispatch can be built"), (other_case, "Swift: only the patches of swift and swift-corelibs-libdispatch can be built"),
                 (hidden, ".0003-hidden.patch is not named like a patch"), (not_a_patch_name, "notes.txt is not named like a patch"),
                 (suffix_case, ".PATCH is not named like a patch"), (gap, "this is number 2 in order"),
                 (from_two, "this is number 1 in order"), (twice, "this is number 2 in order"),
                 (short_number, "1-solo.patch is not named like a patch"), (link, "is not a regular file"),
                 (fifo, "is not a regular file"), (directory, "is not a regular file"), (too_large, "is larger than 1048576 bytes"),
                 (not_a_mail, "is not a `git format-patch` file"), (wrong_place, "the subject says patch 2 of 2, and the file is number 1 of 2"),
                 (wrong_count, "the subject says patch 1 of 3, and the file is number 1 of 2"),
                 (bare_subject_in_a_series, "the subject says patch 1 of 1, and the file is number 2 of 2"),
                 (no_message, "the message says nothing after its subject"), (no_change, "changes no file"),
                 (empty_file, "is not a `git format-patch` file"))
        for damage, message in cases:
            with self.subTest(damage=damage.__name__):
                damage(self.use())
                self.assertIn(message, self.refused())
                self.assertFalse(os.path.exists(self.copy), "sources were prepared from a series that was refused")
                self.assertFalse(os.path.exists(self.build))

    def fill(self, swift, *paths):
        for path in paths:
            shutil.copy(path, swift)

    def test_a_patch_that_is_exactly_the_largest_size_is_read(self):
        first, second = self.pool["two"]
        swift = self.use(first)
        with open(second) as f:
            text = f.read()
        with open(os.path.join(swift, os.path.basename(second)), "w") as f:
            f.write(text + " " * ((1 << 20) - len(text.encode())))
        self.assertEqual(os.path.getsize(os.path.join(swift, os.path.basename(second))), 1 << 20)
        self.assertEqual(self.run_to_end()[0], 0)

    def test_a_swift_build_tree_configured_from_another_source_is_removed(self):
        tree = os.path.join(self.build, "nashi", "swift-linux-" + platform.machine())
        llvm = os.path.join(self.build, "nashi", "llvm-linux-" + platform.machine())
        for home, kept in ((os.path.join(self.root, "swift"), False), (self.copy, True), (None, False)):
            with self.subTest(home=home):
                for directory in (tree, llvm):
                    shutil.rmtree(directory, ignore_errors=True)
                    os.makedirs(directory)
                    with open(os.path.join(directory, "CMakeCache.txt"), "w") as f:
                        f.write("# cache\nOTHER:STRING=x\n" + ("CMAKE_HOME_DIRECTORY:INTERNAL=%s\n" % home if home else ""))
                    open(os.path.join(directory, "built-before"), "w").close()
                lines = len(self.log_lines()) - 1 if os.path.exists(self.log) else 0
                self.assertEqual(self.run_to_end()[0], 0)
                self.assertEqual(os.path.exists(os.path.join(tree, "built-before")), kept)
                self.assertTrue(os.path.exists(os.path.join(llvm, "built-before")))
                said = [l for l in self.log_lines()[lines:] if l.startswith("toolchain/build: removing ")]
                self.assertEqual(len(said), 0 if kept else 1, said)
                if not kept:
                    self.assertIn("removing %s: it was configured from %s, and swift is now built from %s"
                                  % (tree, home or "no one source directory", self.copy), said[0])
                    self.assertLess(self.log_lines().index(said[0]),
                                    [i for i, l in enumerate(self.log_lines()) if l.startswith("toolchain/build: start ")][-1])

    def test_a_swift_build_tree_that_is_no_directory_ends_the_job_with_exit_1(self):
        tree = os.path.join(self.build, "nashi", "swift-linux-" + platform.machine())
        os.makedirs(os.path.dirname(tree))
        elsewhere = os.path.join(self.dir, "elsewhere")
        os.mkdir(elsewhere)
        os.symlink(elsewhere, tree)
        self.start()
        code, line = self.finish()
        status, size, text = self.exit_line()
        self.assertEqual((code, status, text), (1, 1, "%s is not a directory; move it away" % tree))
        self.assertEqual(self.calls(), [])
        self.assertEqual(os.listdir(elsewhere), [])

    # The last good build: its record and a copy of its compiler stay until a job ends with status 0.

    def tree_swiftc(self):
        return os.path.join(self.build, "nashi", "swift-linux-" + platform.machine(), "bin", "swiftc")

    def kept(self, number):
        return os.path.join(self.build, "nashi-kept", str(number), "bin", "swiftc")

    def built_record(self):
        with open(os.path.join(self.build, "nashi-built.json")) as f:
            return json.load(f)

    def to_try(self, series=None):
        """What test_target.py would try in a tree with the series of this test: (compiler, problem)."""
        return test_target.compiler_to_try(TOOL_MODULE, self.build, self.record_base(), series or self.series)

    def compiles_hello(self, swiftc):
        """True when the stand-in compiler at `swiftc` makes a program that prints the hello-world line."""
        source, program = os.path.join(self.dir, "probe.swift"), os.path.join(self.dir, "probe")
        with open(source, "w") as f:
            f.write("joined\n")
        if subprocess.run((swiftc, source, "-o", program), capture_output=True).returncode != 0:
            return False
        return subprocess.run((program,), capture_output=True, text=True).stdout == HELLO + "\n"

    def mark(self, path):
        with open(path) as f:
            return f.read().split("\n")[1]

    def test_the_built_record_names_the_series_and_the_kept_copy_of_the_last_job_that_ended_with_status_0(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        self.assertEqual(first, {"schema": 1, "sources": {"swift": self.record(), DISPATCH: self.dispatch_record()},
                                 "compiler": self.tree_swiftc(),
                                 "kept": self.kept(1), "clang": self.clang_of(1), "stdlib": self.stdlib_of(1)})
        self.assertEqual(self.mark(self.kept(1)), "# mark a")
        self.assertEqual(self.to_try(), (self.kept(1), None))
        for plan in ({"exit": 3}, {"swiftc": "fails"}, {"swiftc": "wrong"}, {"swiftc": "none"}, {"swiftc": "kept-fails"},
                     {"swiftc": "target-fails"}, {"stdlib": "ninja-fails"}, {"overlay": "fails"}):
            with self.subTest(plan=plan):
                self.assertEqual(self.run_to_end(mark="b", **plan)[0], 1)
                self.assertEqual(self.built_record(), first, "a failed job changed the record of the last good build")
                self.assertEqual(self.mark(self.kept(1)), "# mark a", "a failed job changed the kept compiler")
                self.assertEqual(self.to_try(), (self.kept(1), None))
                self.assertTrue(self.compiles_hello(self.kept(1)))
                if "swiftc" in plan and plan["swiftc"] != "none":
                    self.assertEqual(self.mark(self.tree_swiftc()), "# mark b")  # the tree is no longer what the record names
        self.use(*self.pool["solo"])
        self.assertEqual(self.to_try()[0], None)
        self.assertIn("does not begin with the series of this tree", self.to_try()[1])
        self.assertEqual(self.run_to_end(mark="c")[0], 0)
        record = self.built_record()
        self.assertEqual([p["name"] for p in record["sources"]["swift"]["patches"]], [os.path.basename(self.pool["solo"][0])])
        self.assertEqual(record["sources"]["swift"], self.record())
        self.assertNotEqual(record["kept"], first["kept"])
        self.assertEqual(self.mark(record["kept"]), "# mark c")
        self.assertEqual(self.to_try(), (record["kept"], None))

    def test_the_record_and_the_kept_compiler_stay_usable_while_a_job_runs(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        os.unlink(os.path.join(self.build, "nashi", "step-1"))
        self.plan(mark="b")
        self.put("gate-1")
        self.start()
        self.waiting(1)
        self.assertEqual(self.status()[0], 4)
        os.unlink(self.tree_swiftc())  # what a build in place does to the compiler in the tree
        self.assertEqual(self.built_record(), first)
        self.assertEqual(self.to_try(), (self.kept(1), None))
        self.assertTrue(self.compiles_hello(self.kept(1)))
        self.assertEqual(self.mark(self.kept(1)), "# mark a")
        os.unlink(os.path.join(self.standin, "gate-1"))
        self.assertEqual(self.finish()[0], 0)
        self.assertEqual(self.built_record()["kept"], self.kept(2))
        self.assertEqual(self.mark(self.kept(2)), "# mark b")
        self.assertEqual(self.to_try(), (self.kept(2), None))

    def test_the_record_and_the_kept_compiler_stay_usable_after_a_job_that_was_killed(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        os.unlink(os.path.join(self.build, "nashi", "step-1"))
        self.plan(mark="b")
        self.put("gate-1")
        pid = self.start()
        self.waiting(1)
        os.kill(pid, signal.SIGKILL)
        os.kill(self.calls()[-1]["pid"], signal.SIGKILL)
        self.wait(lambda: self.status()[0] != 4, "the lock to be released")
        self.assertIn("interrupted", self.status()[1])
        self.assertEqual(self.built_record(), first)
        self.assertEqual(self.to_try(), (self.kept(1), None))
        self.assertTrue(self.compiles_hello(self.kept(1)))

    def test_without_a_job_that_ended_with_status_0_there_is_no_compiler_to_try_and_the_reason_says_what_to_do(self):
        swiftc, problem = self.to_try()
        self.assertIsNone(swiftc)
        self.assertIn("there is no %s: no job has ended with status 0" % os.path.join(self.build, "nashi-built.json"), problem)
        self.assertTrue(problem.endswith("; run toolchain/build and wait for its exit line with status 0 (toolchain/README.md)"), problem)
        self.assertEqual(self.run_to_end(exit=4)[0], 1)
        self.assertIn("there is no ", self.to_try()[1])
        self.assertFalse(os.path.lexists(os.path.join(self.build, "nashi-kept")), "a failed job kept a compiler")
        self.plan()
        self.put("gate-1")
        os.unlink(os.path.join(self.build, "nashi", "step-1"))
        self.start()
        self.waiting(1)
        swiftc, problem = self.to_try()
        self.assertIsNone(swiftc)
        self.assertIn("there is no ", problem)
        self.assertTrue(problem.endswith("; a job of toolchain/build is running: wait for its exit line with status 0 "
                                         "(toolchain/build --status)"), problem)
        os.unlink(os.path.join(self.standin, "gate-1"))
        self.assertEqual(self.finish()[0], 0)
        self.assertEqual(self.to_try(), (self.kept(1), None))

    def test_a_record_that_names_no_compiler_of_this_build_tree_is_not_tried_and_the_next_job_removes_it(self):
        path = os.path.join(self.build, "nashi-built.json")
        self.assertEqual(self.run_to_end()[0], 0)
        good = self.built_record()
        legacy = {key: value for key, value in good.items() if key != "kept"}
        outside = os.path.join(self.dir, "nashi-kept", "1", "bin", "swiftc")
        os.makedirs(os.path.dirname(outside))
        shutil.copy(self.kept(1), outside)
        os.mkdir(os.path.join(self.build, "nashi-kept", "01"))
        shutil.copytree(os.path.dirname(self.kept(1)), os.path.join(self.build, "nashi-kept", "01", "bin"))
        for record, said in ((dict(good, kept=self.tree_swiftc()), "names the kept compiler"),
                             (dict(good, kept=outside), "names the kept compiler"),
                             (dict(good, kept=self.kept(1) + "/"), "names the kept compiler"),
                             (dict(good, kept=os.path.join(self.build, "nashi-kept", "..", "nashi-kept", "1", "bin", "swiftc")),
                              "names the kept compiler"),
                             (dict(good, kept=os.path.join(self.build, "nashi-kept", "01", "bin", "swiftc")), "names the kept compiler"),
                             (dict(good, kept=7), "names the kept compiler"),
                             (dict(good, kept=None), "names the kept compiler"),
                             (dict(good, kept=self.kept(9)), "which is not there"),
                             (dict(legacy, compiler=self.kept(1)), "names the compiler"),
                             (dict(legacy, compiler=outside), "names the compiler"),
                             ({"schema": 1, "sources": good["sources"]}, "names the compiler None"),
                             (dict(good, schema=2), "is not a record of schema 1"),
                             (dict(legacy, schema=2), "is not a record of schema 1"),
                             (dict(good, sources={}), "lacks what a record of schema 1 holds"),
                             (dict(good, sources={"swift": {"base": self.record_base(), "patches": 3}}),
                              "lacks what a record of schema 1 holds"),
                             ([good], "is not a record of schema 1"),
                             ("{", "is not JSON")):
            with self.subTest(said=said, record=record):
                with open(path, "w") as f:
                    f.write(record if isinstance(record, str) else json.dumps(record))
                swiftc, problem = self.to_try()
                self.assertIsNone(swiftc)
                self.assertIn(said, problem)
                self.assertIn("; run toolchain/build and wait", problem)
        # A job that begins removes such a record, says so, and leaves none when it fails.
        self.assertEqual(self.run_to_end(exit=6)[0], 1)
        self.assertFalse(os.path.lexists(path))
        self.assertEqual(len([l for l in self.log_lines() if l.startswith("toolchain/build: removing %s, which names no compiler "
                                                                          "that stays as it is during this job: " % path)]), 1)
        self.assertEqual(os.listdir(os.path.join(self.build, "nashi-kept")), [])
        self.assertIn("there is no ", self.to_try()[1])
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertEqual(self.to_try(), (self.kept(1), None))

    def strip_kept(self):
        """Make the build tree what the tool left before it kept copies: a record without `kept`, and no copy."""
        record = self.built_record()
        del record["kept"]
        del record["clang"]
        with open(os.path.join(self.build, "nashi-built.json"), "w") as f:
            json.dump(record, f)
        shutil.rmtree(os.path.join(self.build, "nashi-kept"))
        return record

    def test_a_record_of_the_tool_before_it_kept_copies_stands_for_the_compiler_in_the_tree(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        legacy = self.strip_kept()
        self.assertEqual(self.to_try(), (self.tree_swiftc(), None))
        os.chmod(self.tree_swiftc(), 0o644)
        self.assertIn("names the compiler %s, which is not there" % self.tree_swiftc(), self.to_try()[1])
        os.chmod(self.tree_swiftc(), 0o755)
        self.assertEqual(self.to_try(), (self.tree_swiftc(), None))
        self.use(*self.pool["solo"])
        self.assertIn("does not begin with the series of this tree", self.to_try()[1])
        self.assertEqual(self.built_record(), legacy)

    def test_a_job_that_begins_on_such_a_record_keeps_the_compiler_in_the_tree_before_it_changes_it(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        legacy = self.strip_kept()
        os.unlink(os.path.join(self.build, "nashi", "step-1"))
        self.plan(mark="b", swiftc="wrong")
        self.put("gate-1")
        self.start()
        self.waiting(1)
        self.assertEqual(self.built_record(), dict(legacy, kept=self.kept(1)))
        self.assertEqual(self.mark(self.kept(1)), "# mark a")
        self.assertEqual(self.to_try(), (self.kept(1), None))
        os.unlink(os.path.join(self.standin, "gate-1"))
        self.assertEqual(self.finish()[0], 1)
        self.assertEqual(self.mark(self.tree_swiftc()), "# mark b")
        self.assertEqual(self.built_record(), dict(legacy, kept=self.kept(1)))
        self.assertEqual(self.to_try(), (self.kept(1), None))
        self.assertTrue(self.compiles_hello(self.kept(1)))
        self.assertIn("toolchain/build: kept the compiler that %s names as %s"
                      % (os.path.join(self.build, "nashi-built.json"), self.kept(1)), self.log_lines())

    def test_a_job_that_cannot_keep_the_compiler_of_such_a_record_ends_without_building_and_the_record_stays(self):
        path = os.path.join(self.build, "nashi-built.json")
        tree = os.path.join(self.build, "nashi", "swift-linux-" + platform.machine())
        home = os.path.join(self.build, "nashi-kept")
        hello = os.path.join(self.build, "nashi-hello")
        frontend = os.path.join(tree, "bin", "swift-frontend")

        def dangling():
            os.symlink(os.path.join(self.dir, "absent"), os.path.join(tree, "lib", "swift", "gone"))
            return lambda: os.unlink(os.path.join(tree, "lib", "swift", "gone"))

        def no_room():  # the copy cannot be written: a directory that takes no entry
            os.mkdir(home, 0o555)
            return lambda: os.chmod(home, 0o755)

        def copy_fails():  # the compiler of the tree works under its own path and not under the copy's
            with open(frontend) as f:
                lines = f.read().split("\n")
            with open(frontend, "w") as f:
                f.write("\n".join(lines[:2] + ['case "$0" in */nashi-kept/*) exit 1 ;; esac'] + lines[2:]))
            def restore():
                with open(frontend, "w") as f:
                    f.write("\n".join(lines))
            return restore

        def hello_is_a_file():
            shutil.rmtree(hello)
            open(hello, "w").close()
            return lambda: os.unlink(hello)

        unchanged = "; nothing was built, and %s and the compiler it names, %s, are as they were" % (path, self.tree_swiftc())
        for obstacle, status, said in (
                (dangling, 3, "cannot keep a copy of the compiler in %s: " % home),
                (no_room, 3, "cannot keep a copy of the compiler in %s: " % home),
                (copy_fails, 1, "the kept copy of the compiler did not compile the hello-world: status 1"),
                (hello_is_a_file, 1, "%s is not a directory; move it away" % hello)):
            with self.subTest(obstacle=obstacle.__name__):
                if os.geteuid() == 0 and obstacle is no_room:
                    self.skipTest("root writes into a directory without the write bit")
                self.assertEqual(self.run_to_end(layout="links", mark="a")[0], 0)
                legacy = self.strip_kept()
                clear = obstacle()
                self.assertEqual(self.to_try(), (self.tree_swiftc(), None))
                self.assertTrue(self.compiles_hello(self.tree_swiftc()))
                builds, lines = len(self.calls()), len(self.log_lines())
                # A build that ran would leave a compiler with mark b that prints something else.
                got, text = self.run_to_end(layout="links", mark="b", swiftc="wrong")
                self.assertEqual(got, status, text)
                self.assertTrue(text.startswith(said), text)
                self.assertTrue(text.endswith(unchanged), text)
                self.assertEqual(len(self.calls()), builds, "the job built although it could not keep the last good compiler")
                self.assertEqual(self.built_record(), legacy)
                self.assertEqual(self.mark(frontend), "# mark a")
                self.assertEqual(self.to_try(), (self.tree_swiftc(), None))
                self.assertTrue(self.compiles_hello(self.tree_swiftc()))
                self.assertEqual([l for l in self.log_lines()[lines - 1:] if l.startswith("toolchain/build: removing ")], [])
                self.assertEqual(self.status()[0], 1)
                # With the obstacle cleared the next job keeps the copy, and only then builds.
                clear()
                self.assertEqual(self.run_to_end(layout="links", mark="b")[0], 0)
                self.assertEqual(len(self.calls()), builds + 1)
                self.assertEqual(sorted(os.listdir(home)), ["1", "2"])
                self.assertEqual((self.mark(os.path.join(home, "1", "bin", "swift-frontend")),
                                  self.mark(os.path.join(home, "2", "bin", "swift-frontend"))), ("# mark a", "# mark b"))
                self.assertEqual(self.to_try(), (self.kept(2), None))
                shutil.rmtree(home)
                os.unlink(path)

    def test_a_kept_compiler_that_is_gone_or_cannot_be_run_is_not_tried(self):
        self.assertEqual(self.run_to_end()[0], 0)
        os.chmod(self.kept(1), 0o644)
        self.assertEqual(self.to_try()[0], None)
        self.assertIn("names the compiler %s, which is not there" % self.kept(1), self.to_try()[1])
        os.chmod(self.kept(1), 0o755)
        self.assertEqual(self.to_try(), (self.kept(1), None))
        os.unlink(self.kept(1))
        os.mkdir(self.kept(1))
        self.assertIn("which is not there", self.to_try()[1])
        os.rmdir(self.kept(1))
        os.symlink(os.path.join(self.dir, "absent"), self.kept(1))
        self.assertIn("which is not there", self.to_try()[1])
        shutil.rmtree(os.path.join(self.build, "nashi-kept"))
        self.assertIn("which is not there", self.to_try()[1])
        open(os.path.join(self.build, "nashi-kept"), "w").close()
        self.assertIn("which is not there", self.to_try()[1])

    def test_a_record_or_a_kept_directory_of_another_kind_is_not_tried_and_refuses_a_start_without_blocking(self):
        self.assertEqual(self.run_to_end()[0], 0)
        elsewhere = os.path.join(self.dir, "elsewhere")
        for name, what, moved in (("nashi-built.json", "a regular file", os.path.join(elsewhere, "record.json")),
                                  ("nashi-kept", "a directory", os.path.join(elsewhere, "kept"))):
            path = os.path.join(self.build, name)
            os.makedirs(elsewhere, exist_ok=True)
            os.rename(path, moved)
            before = sorted(os.listdir(elsewhere))
            for kind, make, remove in (("link", lambda: os.symlink(moved, path), os.unlink), ("fifo", lambda: os.mkfifo(path), os.unlink),
                                       ("dangling link", lambda: os.symlink(moved + "-absent", path), os.unlink),
                                       ("directory", lambda: os.mkdir(path), os.rmdir), ("file", lambda: open(path, "w").close(), os.unlink)):
                if (kind, what) in (("directory", "a directory"), ("file", "a regular file")):
                    continue
                with self.subTest(name=name, kind=kind):
                    make()
                    swiftc, problem = self.to_try()
                    self.assertIsNone(swiftc)
                    self.assertIn("is not a regular file" if name == "nashi-built.json" else "which is not there", problem)
                    self.assertIn("%s is not %s; move it away" % (path, what), self.refused())
                    run = self.tool("--status")
                    self.assertEqual(run.returncode, 1, run.stdout + run.stderr)
                    self.assertIn("%s is not %s" % (path, what), run.stderr)
                    self.assertEqual(sorted(os.listdir(elsewhere)), before)
                    remove(path)
            os.rename(moved, path)
            self.assertEqual(self.to_try(), (self.kept(1), None))

    def test_a_job_that_begins_removes_every_kept_copy_but_the_one_the_record_names(self):
        home = os.path.join(self.build, "nashi-kept")
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        self.assertEqual(self.run_to_end(mark="b")[0], 0)
        self.assertEqual(sorted(os.listdir(home)), ["1", "2"])  # a reader of the record before still has its compiler
        self.assertEqual((self.mark(self.kept(1)), self.mark(self.kept(2))), ("# mark a", "# mark b"))
        outside = os.path.join(self.dir, "outside")
        os.mkdir(outside)
        open(os.path.join(outside, "file"), "w").close()
        os.makedirs(os.path.join(home, "7", "bin"))  # what a job that was killed while it copied leaves
        open(os.path.join(home, "7", "bin", "swift-frontend"), "w").close()
        open(os.path.join(home, "stray"), "w").close()
        os.symlink(outside, os.path.join(home, "5"))
        os.mkfifo(os.path.join(home, ".hidden"))
        os.unlink(os.path.join(self.build, "nashi", "step-1"))
        self.plan(mark="c")
        self.put("gate-1")
        self.start()
        self.waiting(1)
        self.assertEqual(os.listdir(home), ["2"])
        self.assertEqual(os.listdir(outside), ["file"], "the job removed through a link")
        self.assertEqual(self.to_try(), (self.kept(2), None))
        os.unlink(os.path.join(self.standin, "gate-1"))
        self.assertEqual(self.finish()[0], 0)
        self.assertEqual(sorted(os.listdir(home)), ["2", "3"])
        self.assertEqual(self.built_record()["kept"], self.kept(3))
        self.assertEqual((self.mark(self.kept(2)), self.mark(self.kept(3))), ("# mark b", "# mark c"))

    def test_the_kept_copy_is_the_compiler_under_its_names_and_its_resources_without_a_link_into_the_tree(self):
        self.assertEqual(self.run_to_end(layout="links", mark="a")[0], 0)
        copy = os.path.dirname(os.path.dirname(self.kept(1)))
        tree = os.path.join(self.build, "nashi", "swift-linux-" + platform.machine())
        found = {}
        for directory, names, files in os.walk(copy):
            for name in names + files:
                path = os.path.join(directory, name)
                found[os.path.relpath(path, copy)] = os.readlink(path) if os.path.islink(path) else (
                    "directory" if os.path.isdir(path) else "file")
        machine = platform.machine()
        self.assertEqual(found, {"bin": "directory", "bin/swift-frontend": "file", "bin/swiftc": "swift-frontend",
                                 "bin/swift-autolink-extract": "swift-frontend", "lib": "directory", "lib/swift": "directory",
                                 "lib/swift/shims": "directory", "lib/swift/shims/Shim.h": "file", "lib/swift/clang": "directory",
                                 "lib/swift/clang/include": "directory", "lib/swift/clang/include/stddef.h": "file",
                                 # The clang of the target: clang and lld under their names, the resource
                                 # directory, a configuration file per triple, and the registration object.
                                 "bin/clang-21": "file", "bin/clang": "clang-21", "bin/clang++": "clang-21",
                                 "bin/lld": "file", "bin/ld.lld": "lld",
                                 "bin/aarch64-nashi-linux-gnu.cfg": "file", "bin/arm64-nashi-linux-gnu.cfg": "file",
                                 "bin/x86_64-nashi-linux-gnu.cfg": "file",
                                 "lib/clang": "directory", "lib/clang/21": "directory", "lib/clang/21/include": "directory",
                                 "lib/clang/21/include/stdarg.h": "file", "lib/swift/nashi": "directory",
                                 "lib/swift/nashi/" + machine: "directory", "lib/swift/nashi/%s/objcrt.o" % machine: "file",
                                 # The standard library of the target, with the libraries it loads beside it,
                                 # and the Blocks runtime where the build script left it for the host.
                                 **{"lib/swift/nashi/" + name: "file" for name in self.stdlib_names()},
                                 **{"lib/swift/nashi/%s.swiftmodule" % module: "directory" for module in MODULES + ("Dispatch",)},
                                 # The headers of libdispatch, with the module map of its overlay.
                                 "lib/swift/dispatch": "directory", "lib/swift/os": "directory",
                                 **{"lib/swift/" + name: "file" for name in DISPATCH_HEADERS + ["dispatch/module.modulemap"]},
                                 "lib/swift/nashi/libobjc.so": "file", "lib/swift/nashi/%s/libobjc.so" % machine: "file",
                                 "lib/swift/linux": "directory", "lib/swift/linux/" + machine: "directory",
                                 "lib/swift/linux/%s/libBlocksRuntime.so" % machine: "file",
                                 "lib/swift/linux/%s/libdispatch.so" % machine: "file",
                                 })
        self.assertTrue(os.access(os.path.join(copy, "bin", "swift-frontend"), os.X_OK))
        self.assertTrue(os.path.islink(os.path.join(tree, "lib", "swift", "clang")))
        # A later job changes the tree, and what its links point to, and the copy is as it was.
        self.assertEqual(self.run_to_end(layout="links", mark="b", swiftc="wrong")[0], 1)
        for path, text in (("lib/swift/clang/include/stddef.h", "clang %s\n"), ("lib/swift/shims/Shim.h", "shim %s\n")):
            with open(os.path.join(copy, path)) as f:
                self.assertEqual(f.read(), text % "a")
            with open(os.path.join(tree, path)) as f:
                self.assertEqual(f.read(), text % "b")
        self.assertEqual(self.mark(self.kept(1)), "# mark a")
        self.assertTrue(self.compiles_hello(self.kept(1)))
        self.assertTrue(self.compiles_hello(os.path.join(copy, "bin", "swift-autolink-extract")))

    def test_a_copy_that_cannot_compile_the_hello_world_is_not_recorded(self):
        status, text = self.run_to_end(swiftc="kept-fails")
        self.assertEqual((status, text), (1, "the kept copy of the compiler did not compile the hello-world: status 1"))
        self.assertIn("standin swiftc: error in the copy", self.log_lines())
        self.assertFalse(os.path.exists(os.path.join(self.build, "nashi-built.json")))
        self.assertIn("there is no ", self.to_try()[1])
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertEqual(os.listdir(os.path.join(self.build, "nashi-kept")), ["1"])
        self.assertEqual(self.to_try(), (self.kept(1), None))

    def test_a_compiler_that_cannot_be_copied_ends_the_job_with_exit_3_and_the_last_good_build_stays(self):
        self.assertEqual(self.run_to_end(layout="links", mark="a")[0], 0)
        first = self.built_record()
        status, text = self.run_to_end(layout="dangling", mark="b")
        self.assertEqual(status, 3, text)
        self.assertIn("cannot keep a copy of the compiler in %s: " % os.path.join(self.build, "nashi-kept"), text)
        self.assertEqual(self.status()[0], 1)
        self.assertEqual(self.built_record(), first)
        self.assertEqual(self.to_try(), (self.kept(1), None))
        self.assertEqual(self.mark(self.kept(1)), "# mark a")

    # The clang of the target: the runtime's objcrt.o, and the clang kept with its configuration files.

    def clang_of(self, number):
        return os.path.join(os.path.dirname(self.kept(number)), "clang")

    def llvm(self):
        return os.path.join(self.build, "nashi", "llvm-linux-" + platform.machine())

    def read(self, *parts):
        with open(os.path.join(*parts)) as f:
            return f.read()

    # The standard library of the target: a second configuration of the copy, built by cmake and ninja.

    def stdlib_of(self, number):
        return os.path.join(self.build, "nashi-kept", str(number), "lib", "swift", "nashi")

    def stdlib_names(self):
        """The files a job installs below lib/swift/nashi beside objcrt.o, but for the links."""
        machine = platform.machine()
        return (TOOL_MODULE.stdlib_files(machine) + ["libobjc.so.A", machine + "/libobjc.so.A"]
                + ["libBlocksRuntime.so", machine + "/libBlocksRuntime.so", "libdispatch.so", machine + "/libdispatch.so"]
                + self.overlay_names())

    def overlay_names(self):
        """The files of the Swift overlay of libdispatch below lib/swift/nashi."""
        machine = platform.machine()
        triple = machine + "-nashi-linux-gnu"
        return ["Dispatch.swiftmodule/%s.%s" % (triple, suffix) for suffix in ("swiftmodule", "swiftinterface", "swiftdoc")] + [
            "libswiftDispatch.so", machine + "/libswiftDispatch.so"]

    def host_library(self, name):
        machine = platform.machine()
        return os.path.join(self.build, "nashi", "swift-linux-" + machine, "lib", "swift", "linux", machine, name)

    def dispatch_package(self):
        name = "libdispatch-linux-" + platform.machine()
        return os.path.join(self.build, "nashi", "swift-linux-" + platform.machine(), name + "-prefix", "src", name + "-build",
                            "cmake", "modules")

    def test_the_files_of_the_standard_library_are_a_module_and_a_library_for_every_name_and_the_c_library_s_module_map(self):
        machine = platform.machine()
        triple = machine + "-nashi-linux-gnu"
        expected = []
        for module in MODULES:
            library = "libswift%s.so" % ("Core" if module == "Swift" else module)
            expected += ["%s.swiftmodule/%s.swiftmodule" % (module, triple), library, "%s/%s" % (machine, library)]
        expected += [machine + "/swiftrt.o", machine + "/glibc.modulemap", machine + "/SwiftGlibc.h"]
        self.assertEqual(sorted(TOOL_MODULE.stdlib_files(machine)), sorted(expected))
        self.assertEqual(len(set(expected)), 33)
        self.assertEqual(sorted(TOOL_MODULE.library_files(machine)),
                         sorted(where + name for where in ("", machine + "/")
                                for name in ("libobjc.so", "libBlocksRuntime.so", "libdispatch.so")))

    def tree_stdlib(self):
        return os.path.join(self.build, "nashi", "swift-linux-" + platform.machine(), "lib", "swift", "nashi")

    def test_a_job_builds_the_standard_library_of_the_target_with_the_built_compilers_and_installs_it(self):
        self.assertEqual(self.run_to_end("--jobs", "1", mark="a")[0], 0)
        machine, swift = platform.machine(), os.path.join(self.build, "nashi", "swift-linux-" + platform.machine())
        cmake, ninja = self.calls("stdlib-calls.jsonl")
        self.assertEqual((cmake["name"], ninja["name"], cmake["cwd"], ninja["cwd"]), ("cmake", "ninja", self.build, self.build))
        tree = os.path.join(self.build, "nashi-stdlib")
        self.assertEqual(cmake["argv"][:6], ["-G", "Ninja", "-S", self.copy, "-B", tree])
        options = dict(arg[2:].split("=", 1) for arg in cmake["argv"][6:])
        self.assertEqual(len(options), len(cmake["argv"]) - 6, "an option is given twice, or is no -D option")
        runtime, version = os.path.join(self.build, "nashi-objc4"), TOOL_MODULE.ios_version()
        for name, value in (
                ("SWIFT_SDK_LINUX_IS_NASHI", "TRUE"), ("SWIFT_STDLIB_ENABLE_OBJC_INTEROP", "TRUE"), ("SWIFT_SDKS", "LINUX"),
                # The libraries are built for the iOS version a process of the target presents.
                ("SWIFT_SDK_LINUX_NASHI_DEPLOYMENT_VERSION", version),
                # Beside the core: the overlay of the C library, the two modules swiftc imports by itself, and
                # Synchronization and Observation; Concurrency on the libdispatch of the host, found as a package.
                ("SWIFT_BUILD_DYNAMIC_SDK_OVERLAY", "TRUE"), ("SWIFT_BUILD_STATIC_SDK_OVERLAY", "FALSE"),
                ("SWIFT_STDLIB_BUILD_ONLY_CORE_MODULES", "FALSE"), ("SWIFT_ENABLE_EXPERIMENTAL_CONCURRENCY", "TRUE"),
                ("SWIFT_CONCURRENCY_GLOBAL_EXECUTOR", "dispatch"), ("dispatch_DIR", self.dispatch_package()),
                ("SWIFT_ENABLE_DISPATCH", "TRUE"),
                ("SWIFT_ENABLE_EXPERIMENTAL_STRING_PROCESSING", "TRUE"),
                ("SWIFT_PATH_TO_STRING_PROCESSING_SOURCE", os.path.join(self.root, "swift-experimental-string-processing")),
                ("SWIFT_ENABLE_SYNCHRONIZATION", "TRUE"), ("SWIFT_ENABLE_EXPERIMENTAL_OBSERVATION", "TRUE"),
                # Not built for the target.
                ("SWIFT_BUILD_TEST_SUPPORT_MODULES", "FALSE"), ("SWIFT_ENABLE_EXPERIMENTAL_CXX_INTEROP", "FALSE"),
                ("SWIFT_ENABLE_EXPERIMENTAL_DISTRIBUTED", "FALSE"), ("SWIFT_ENABLE_EXPERIMENTAL_DIFFERENTIABLE_PROGRAMMING", "FALSE"),
                ("SWIFT_ENABLE_VOLATILE", "FALSE"), ("SWIFT_ENABLE_RUNTIME_MODULE", "FALSE"), ("SWIFT_ENABLE_BACKTRACING", "FALSE"),
                ("SWIFT_SHOULD_BUILD_EMBEDDED_STDLIB", "FALSE"),
                ("SWIFT_HOST_VARIANT_ARCH", machine), ("SWIFT_INCLUDE_TOOLS", "FALSE"), ("SWIFT_BUILD_DYNAMIC_STDLIB", "TRUE"),
                ("SWIFT_STDLIB_ASSERTIONS", "FALSE"), ("SWIFT_STDLIB_BUILD_TYPE", "Release"), ("SWIFT_USE_LINKER", "lld"),
                ("SWIFT_NATIVE_SWIFT_TOOLS_PATH", os.path.join(swift, "bin")),
                ("SWIFT_NATIVE_CLANG_TOOLS_PATH", os.path.join(self.llvm(), "bin")),
                ("SWIFT_BUILD_RUNTIME_WITH_HOST_COMPILER", "FALSE"),
                ("LLVM_DIR", os.path.join(self.llvm(), "lib", "cmake", "llvm")),
                # The runtime's sources: the headers of the Objective-C runtime the job built, the declarations
                # of the series, the runtime and the iOS version of oracle/ORACLE_ENV.json.
                ("SWIFT_STDLIB_EXTRA_C_COMPILE_FLAGS", ";".join((
                    "-isystem" + os.path.join(runtime, "include"), "-isystem" + os.path.join(self.copy, "stdlib", "include", "nashi"),
                    "-fobjc-runtime=ios-" + version, "-DSWIFT_RUNTIME_OS_VERSION_MAJOR=" + version.split(".")[0],
                    "-DSWIFT_RUNTIME_OS_VERSION_MINOR=" + version.split(".")[1]))),
                # Every shared library: the registration object, the runtime's library and the Blocks runtime by their files.
                ("CMAKE_SHARED_LINKER_FLAGS", " ".join((
                    os.path.join(runtime, "lib", "objcrt.o"), os.path.join(runtime, "lib", "libobjc.so"),
                    os.path.join(swift, "lib", "swift", "linux", machine, "libBlocksRuntime.so"), "-Wl,-z,nostart-stop-gc")))):
            self.assertEqual(options.get(name), value, name)
        self.assertNotIn("SWIFT_STDLIB_STABLE_ABI", options)  # library evolution is the project's default, and stays
        self.assertEqual(ninja["argv"], ["-C", tree, "-j", "1", "swift-stdlib-nashi-" + machine])
        self.assertEqual((cmake["bytecode"], ninja["bytecode"]), ("1", "1"))
        lines = self.log_lines()
        self.assertLess(lines.index("standin runtime: good"), lines.index("standin cmake: good"))
        self.assertLess(lines.index("standin cmake: good"), lines.index("standin ninja: good"))
        for home in (self.tree_stdlib(), self.stdlib_of(1)):
            for name in TOOL_MODULE.stdlib_files(machine):
                self.assertEqual(self.read(home, name), "%s a\n" % name)
            for directory in (home, os.path.join(home, machine)):
                self.assertEqual(self.read(directory, "libobjc.so.A"), "libobjc a\n")
                # The link of the runtime's build is kept in the tree; the copy has no link, and holds the file twice.
                self.assertEqual(os.path.islink(os.path.join(directory, "libobjc.so")), home == self.tree_stdlib())
                self.assertEqual(self.read(directory, "libobjc.so"), "libobjc a\n")
                self.assertEqual(self.read(directory, "libBlocksRuntime.so"), "blocks a\n")
                self.assertEqual(self.read(directory, "libdispatch.so"), "dispatch a\n")
            self.assertEqual(self.read(home, machine, "objcrt.o"), "objcrt a\n")
        self.assertEqual(TOOL_MODULE.good_stdlib(self.build), (self.kept(1), machine + "-nashi-linux-gnu"))

    def test_the_hello_world_is_tried_for_the_target_with_the_kept_copy(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        triple = platform.machine() + "-nashi-linux-gnu"
        with open(os.path.join(self.standin, "swiftc-calls")) as f:
            calls = [line.split() for line in f.read().splitlines()]
        self.assertEqual([(call[0], call[4:]) for call in calls],
                         [(self.tree_swiftc(), []), (self.kept(1), []), (self.kept(1), ["-target", triple])])
        kept = "the kept copy of the compiler, for %s," % triple
        for plan, text in (({"swiftc": "target-fails"}, kept + " did not compile the hello-world: status 1"),):
            with self.subTest(plan=plan):
                self.assertEqual(self.run_to_end(mark="b", **plan), (1, text))
                self.assertEqual(TOOL_MODULE.good_stdlib(self.build), (self.kept(1), triple))
                self.assertEqual(self.read(self.stdlib_of(1), "libswiftCore.so"), "libswiftCore.so a\n")

    def test_what_an_earlier_job_installed_of_the_standard_library_is_removed_but_for_objcrt(self):
        machine = platform.machine()
        self.assertEqual(self.run_to_end(mark="a", **{"stdlib-more": ["Old.swiftmodule/x.swiftmodule", "libswiftOld.so",
                                                                       machine + "/libswiftOld.so"]})[0], 0)
        self.assertEqual(self.read(self.tree_stdlib(), "Old.swiftmodule", "x.swiftmodule"), "Old.swiftmodule/x.swiftmodule a\n")
        shutil.rmtree(os.path.join(self.build, "nashi-stdlib"))
        self.assertEqual(self.run_to_end(mark="b")[0], 0)
        for home in (self.tree_stdlib(), self.stdlib_of(2)):
            found = set()
            for directory, names, files in os.walk(home):
                found.update(os.path.relpath(os.path.join(directory, name), home) for name in files)
            self.assertEqual(found, set(self.stdlib_names()) | {"libobjc.so", machine + "/libobjc.so", machine + "/objcrt.o"})
            self.assertEqual(self.read(home, machine, "objcrt.o"), "objcrt b\n")
            self.assertEqual(self.read(home, "libswiftCore.so"), "libswiftCore.so b\n")

    def test_a_standard_library_that_is_not_built_ends_the_job_with_exit_1_and_the_last_good_build_stays(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first, machine = self.built_record(), platform.machine()
        built = os.path.join(self.build, "nashi-stdlib", "lib", "swift", "nashi")
        swift = os.path.join(self.build, "nashi", "swift-linux-" + machine)
        cmake, ninja = (os.path.join(self.bin, name) for name in ("cmake", "ninja"))
        files = TOOL_MODULE.stdlib_files(machine)
        left = "the build of the standard library of the target ended with status 0 but left no %s"
        plans = [({"stdlib": "cmake-fails"}, "the standard library of the target was not configured: %s ended with status 1" % cmake, 1),
                 ({"stdlib": "ninja-fails"}, "the standard library of the target was not built: %s ended with status 1" % ninja, 2),
                 ({"blocks": "none"}, "the build ended with status 0 but left no %s"
                  % os.path.join(swift, "lib", "swift", "linux", machine, "libBlocksRuntime.so"), 0),
                 ({"dispatch": "none"}, "the build ended with status 0 but left no %s" % self.host_library("libdispatch.so"), 0),
                 ({"dispatch-package": "none"}, "the build ended with status 0 but left no %s"
                  % os.path.join(self.dispatch_package(), "dispatchConfig.cmake"), 0),
                 ({"libobjc": "none"}, "%s ended with status 0 but left no libobjc.so in %s"
                  % (self.objc4, os.path.join(self.build, "nashi-objc4", "lib")), 0)]
        plans += [({"stdlib": "lacks-%d" % index}, left % os.path.join(built, name), 2) for index, name in enumerate(files)]
        plans += [({"stdlib": "empty-0"}, left % os.path.join(built, files[0]), 2)]
        for plan, text, steps in plans:
            with self.subTest(plan=plan):
                before = len(self.calls("stdlib-calls.jsonl"))
                self.assertEqual(self.run_to_end(mark="b", **plan), (1, text))
                self.assertEqual(len(self.calls("stdlib-calls.jsonl")) - before, steps)
                self.assertEqual(self.built_record(), first)
                self.assertEqual(TOOL_MODULE.good_stdlib(self.build), (self.kept(1), machine + "-nashi-linux-gnu"))
                self.assertEqual(os.listdir(os.path.join(self.build, "nashi-kept")), ["1"])
                # Nothing of the build that failed is installed: the tree still holds the library of the job before.
                self.assertEqual(self.read(self.tree_stdlib(), "libswiftCore.so"), "libswiftCore.so a\n")
        self.assertEqual(self.run_to_end(mark="c")[0], 0)
        self.assertEqual(self.read(self.stdlib_of(2), "libswiftCore.so"), "libswiftCore.so c\n")

    def test_a_compiler_that_fails_its_hello_world_gets_no_standard_library_of_the_target(self):
        self.assertEqual(self.run_to_end(mark="a", swiftc="wrong")[0], 1)
        self.assertEqual(self.calls("stdlib-calls.jsonl"), [])
        self.assertFalse(os.path.lexists(os.path.join(self.build, "nashi-stdlib")))

    # The Swift overlay of libdispatch: compiled by the compiler of the tree from the patched copy of
    # libdispatch, against the libdispatch.so beside the standard library of the target.

    def overlay_calls(self):
        try:
            with open(os.path.join(self.standin, "overlay-calls"), "rb") as f:
                lines = f.read().split(b"\n")
        except FileNotFoundError:
            return []
        self.assertEqual(lines[-1], b"")
        return [[word.decode() for word in line.split(b"\0")[:-1]] for line in lines[:-1]]

    def test_a_job_builds_the_swift_overlay_of_libdispatch_from_the_patched_copy_and_installs_it_with_the_library(self):
        self.assertEqual(self.run_to_end("--jobs", "1", mark="a")[0], 0)
        machine, swift = platform.machine(), os.path.join(self.build, "nashi", "swift-linux-" + platform.machine())
        triple, copy = machine + "-nashi-linux-gnu", os.path.join(self.root, DISPATCH + "-nashi")
        tree = os.path.join(self.build, "nashi-dispatch")
        (call,) = self.overlay_calls()
        program, cwd, argv = call[0], call[1], call[2:]
        self.assertEqual((program, cwd), (self.tree_swiftc(), self.build))
        self.assertEqual(argv[:2], ["-target", triple])

        def value(option):
            self.assertEqual(argv.count(option), 1, option)
            return argv[argv.index(option) + 1]
        # Linked by the clang and lld of the tree, as the libraries of the target are.
        self.assertEqual(value("-tools-directory"), os.path.join(self.llvm(), "bin"))
        self.assertEqual((value("-module-name"), value("-module-link-name"), value("-swift-version")), ("Dispatch", "swiftDispatch", "5"))
        for flag in ("-enable-library-evolution", "-emit-library", "-emit-module", "-parse-as-library", "-O",
                     "-whole-module-optimization", "-no-toolchain-stdlib-rpath"):
            self.assertIn(flag, argv)
        self.assertEqual(value("-o"), os.path.join(tree, "libswiftDispatch.so"))
        self.assertEqual(value("-emit-module-path"), os.path.join(tree, "Dispatch.swiftmodule", triple + ".swiftmodule"))
        self.assertEqual(value("-emit-module-interface-path"), os.path.join(tree, "Dispatch.swiftmodule", triple + ".swiftinterface"))
        # The sources and shims of the patched copy, never of the checkout, which stays at its pin.
        self.assertEqual([word for word in argv if word.endswith(".swift")],
                         [os.path.join(copy, "src", "swift", name) for name in DISPATCH_SOURCES])
        self.assertEqual(value("-I"), os.path.join(copy, "src", "swift", "shims"))
        self.assertIn("-I" + os.path.join(copy, "src", "swift", "shims"), argv)
        # Linked against the libdispatch.so beside the standard library of the target, and loaded from beside it:
        # no libdispatch of its own, and no search path that leads to another.
        self.assertEqual(value("-L"), os.path.join(swift, "lib", "swift", "nashi", machine))
        self.assertEqual([word for word in argv if word.startswith("-L") or word.startswith("-l")], ["-L"])
        self.assertEqual(argv[argv.index("-rpath") - 1:argv.index("-rpath") + 3], ["-Xlinker", "-rpath", "-Xlinker", "$ORIGIN"])
        self.assertEqual(argv[argv.index("-soname") - 1:argv.index("-soname") + 3],
                         ["-Xlinker", "-soname", "-Xlinker", "libswiftDispatch.so"])
        self.assertEqual([word for word in argv if word.endswith((".c", ".so", ".a", ".o"))],
                         [os.path.join(tree, "libswiftDispatch.so"), "libswiftDispatch.so"])  # the output, and its soname
        # After the standard library, which it imports and links against, and before the copy is kept.
        lines = self.log_lines()
        self.assertLess(lines.index("standin ninja: good"), lines.index("standin swiftc: overlay good"))
        for home in (self.tree_stdlib(), self.stdlib_of(1)):
            swift_lib = os.path.dirname(home)
            for name in DISPATCH_HEADERS:  # the headers of the libdispatch.so of the target, as its build installed them
                self.assertEqual(self.read(swift_lib, name), "header %s a\n" % name)
            self.assertEqual(self.read(swift_lib, "dispatch", "module.modulemap"), "dispatch/generic/module.modulemap as patched\n")
            for name in ("Dispatch.swiftmodule/%s.swiftmodule" % triple, "Dispatch.swiftmodule/%s.swiftinterface" % triple,
                         "Dispatch.swiftmodule/%s.swiftdoc" % triple):
                self.assertEqual(self.read(home, name).split()[1], "a")
            for directory in (home, os.path.join(home, machine)):
                self.assertEqual(self.read(directory, "libswiftDispatch.so"), "overlay a\n")
                self.assertTrue(os.access(os.path.join(directory, "libswiftDispatch.so"), os.X_OK))
                # One libdispatch: the host's, as before.
                self.assertEqual(sorted(name for name in os.listdir(directory) if "dispatch" in name.lower()),
                                 sorted(["libdispatch.so", "libswiftDispatch.so"] + (["Dispatch.swiftmodule"] if directory == home else [])))
                self.assertEqual(self.read(directory, "libdispatch.so"), "dispatch a\n")
        with open(os.path.join(self.root, DISPATCH, "dispatch", "generic", "module.modulemap")) as f:
            self.assertEqual(f.read(), "dispatch/generic/module.modulemap at the pin\n")
        self.assertEqual(TOOL_MODULE.good_stdlib(self.build), (self.kept(1), triple))
        # A later job builds it again, and replaces what the job before installed.
        self.assertEqual(self.run_to_end(mark="b")[0], 0)
        self.assertEqual(len(self.overlay_calls()), 2)
        self.assertEqual(self.read(self.stdlib_of(2), "libswiftDispatch.so"), "overlay b\n")
        self.assertEqual(self.read(os.path.dirname(self.stdlib_of(2)), DISPATCH_HEADERS[0]), "header %s b\n" % DISPATCH_HEADERS[0])

    def test_the_files_of_the_overlay_are_its_module_its_library_and_the_headers_upstream_installs(self):
        machine = platform.machine()
        self.assertEqual(sorted(TOOL_MODULE.dispatch_files(machine)), sorted(self.overlay_names()))
        self.assertEqual(sorted(TOOL_MODULE.dispatch_header_files()), sorted(DISPATCH_HEADERS + ["dispatch/module.modulemap"]))
        self.assertEqual(TOOL_MODULE.DISPATCH_SOURCES, DISPATCH_SOURCES)

    def test_what_an_earlier_overlay_build_left_is_removed_before_the_next(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        tree, swift_lib = os.path.join(self.build, "nashi-dispatch"), os.path.dirname(self.tree_stdlib())
        for path in (os.path.join(tree, "stale.o"), os.path.join(swift_lib, "dispatch", "stale.h"), os.path.join(swift_lib, "os", "stale.h")):
            with open(path, "w") as f:
                f.write("stale\n")
        self.assertEqual(self.run_to_end(mark="b")[0], 0)
        self.assertFalse(os.path.lexists(os.path.join(tree, "stale.o")))
        for home in (swift_lib, os.path.dirname(self.stdlib_of(2))):
            for directory in ("dispatch", "os"):
                self.assertEqual(sorted(os.listdir(os.path.join(home, directory))),
                                 sorted(os.path.basename(name) for name in DISPATCH_HEADERS + ["dispatch/module.modulemap"]
                                        if name.startswith(directory + "/")))

    def test_an_overlay_that_is_not_built_ends_the_job_with_exit_1_and_the_last_good_build_stays(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first, machine = self.built_record(), platform.machine()
        triple, tree = machine + "-nashi-linux-gnu", os.path.join(self.build, "nashi-dispatch")
        headers = os.path.join(self.build, "nashi", "swift-linux-" + machine, "libdispatch-linux-%s-prefix" % machine, "include")
        left = "the build of the Swift overlay of libdispatch ended with status 0 but left no %s"
        plans = [({"overlay": "fails"}, "the Swift overlay of libdispatch was not built: %s ended with status 1" % self.tree_swiftc(), 1),
                 ({"overlay": "lacks-0"}, left % os.path.join(tree, "libswiftDispatch.so"), 1),
                 ({"overlay": "empty-library"}, left % os.path.join(tree, "libswiftDispatch.so"), 1),
                 ({"overlay": "lacks-1"}, left % os.path.join(tree, "Dispatch.swiftmodule", triple + ".swiftmodule"), 1),
                 ({"overlay": "lacks-2"}, left % os.path.join(tree, "Dispatch.swiftmodule", triple + ".swiftinterface"), 1),
                 ({"overlay": "lacks-3"}, left % os.path.join(tree, "Dispatch.swiftmodule", triple + ".swiftdoc"), 1)]
        plans += [({"dispatch-headers": "lacks-" + name}, "the Swift overlay of libdispatch was not built: there is no %s"
                   % os.path.join(headers, name), 0) for name in (DISPATCH_HEADERS[0], DISPATCH_HEADERS[-1])]
        for plan, text, calls in plans:
            with self.subTest(plan=plan):
                before = len(self.overlay_calls())
                self.assertEqual(self.run_to_end(mark="b", **plan), (1, text))
                self.assertEqual(len(self.overlay_calls()) - before, calls)
                self.assertEqual(self.built_record(), first)
                self.assertEqual(TOOL_MODULE.good_stdlib(self.build), (self.kept(1), triple))
                self.assertEqual(os.listdir(os.path.join(self.build, "nashi-kept")), ["1"])
                self.assertEqual(self.read(self.stdlib_of(1), "libswiftDispatch.so"), "overlay a\n")
        self.assertEqual(self.run_to_end(mark="c")[0], 0)
        self.assertEqual(self.read(self.stdlib_of(2), "libswiftDispatch.so"), "overlay c\n")

    def test_an_overlay_directory_of_another_kind_refuses_a_start(self):
        os.makedirs(self.build)
        with open(os.path.join(self.build, "nashi-dispatch"), "w") as f:
            f.write("not a directory\n")
        self.assertIn("nashi-dispatch is not a directory; move it away", self.refused())

    def test_a_series_without_one_for_libdispatch_is_refused_and_the_record_names_both(self):
        self.use(*self.pool["two"])
        shutil.rmtree(os.path.join(self.series, DISPATCH))
        self.assertIn("there is no patch series of %s at" % DISPATCH, self.refused())
        os.mkdir(os.path.join(self.series, DISPATCH))
        self.assertIn("holds no patch", self.refused())
        os.rmdir(os.path.join(self.series, DISPATCH))
        shutil.copytree(os.path.join(self.patches, DISPATCH), os.path.join(self.series, DISPATCH))
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        record = self.built_record()["sources"][DISPATCH]
        self.assertEqual(record, self.dispatch_record())
        self.assertEqual([p["name"] for p in record["patches"]], sorted(os.listdir(os.path.join(self.patches, DISPATCH))))
        self.assertEqual(len(record["patches"]), 1)

    def at_the_stdlib(self):
        """Start a job on a tree of one good build and wait until ninja waits at the gate; the job's pid."""
        self.plan(mark="b", **{"stdlib-child": "ninja"})
        self.put("stdlib-gate")
        pid = self.start()
        self.wait(lambda: os.path.exists(os.path.join(self.standin, "stdlib-waiting")), "the build of the standard library to start")
        return pid

    def stopped_stdlib(self, first):
        call = self.calls("stdlib-calls.jsonl")[-1]
        self.assertEqual(call["name"], "ninja")
        self.assertFalse(alive(call["pid"]), "the build of the standard library outlived its job")
        self.assertFalse(alive(call["child"]), "a child of the build of the standard library outlived its job")
        self.assertEqual(self.built_record(), first)
        self.assertEqual(os.listdir(os.path.join(self.build, "nashi-kept")), ["1"])
        self.assertEqual(self.read(self.tree_stdlib(), "libswiftCore.so"), "libswiftCore.so a\n")
        return call

    def test_a_job_told_to_stop_during_the_build_of_the_standard_library_ends_that_build_and_keeps_nothing(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        pid = self.at_the_stdlib()
        os.kill(pid, signal.SIGTERM)
        code, line = self.finish()
        self.assertEqual((code, self.exit_line()[0]), (1, 1))
        self.assertIn("the standard library of the target was not built: stopped by signal %d" % signal.SIGTERM, self.exit_line()[2])
        self.stopped_stdlib(first)

    def test_the_build_of_the_standard_library_runs_in_a_session_of_its_own_under_the_limits_of_the_compiler_build(self):
        self.assertEqual(self.run_to_end("--jobs", "1", mark="a")[0], 0)
        (build,) = self.calls()
        for call in self.calls("stdlib-calls.jsonl"):
            self.assertEqual(call["session"], call["pid"])
            self.assertNotEqual(call["session"], call["job-session"])
            if scope_available():
                self.assertEqual(call["limits"], build["limits"])

    def test_a_build_of_the_standard_library_is_stopped_when_less_than_a_tenth_of_the_disk_is_free(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        self.at_the_stdlib()
        self.df(1000 * GIB, 100 * GIB - 1)
        code, line = self.finish()
        self.assertEqual(self.exit_line()[0], 1)
        self.assertIn("the standard library of the target was not built: stopped: ", self.exit_line()[2])
        self.assertIn("less than 10%", self.exit_line()[2])
        self.stopped_stdlib(first)

    def test_a_step_of_the_standard_library_that_does_not_end_in_its_time_is_ended_with_every_process_of_it(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        self.plan(mark="b", **{"stdlib-child": "ninja"})
        self.put("stdlib-gate")
        log = os.open(self.log, os.O_RDWR | os.O_APPEND)
        lock = os.open(os.path.join(self.build, "nashi-build.lock"), os.O_RDWR)
        self.addCleanup(os.close, log)
        self.addCleanup(os.close, lock)
        os.pwrite(lock, b"%d\n" % os.getpid(), 0)
        job = TOOL_MODULE.Job(self.root, self.build, log, lock, 1, first["sources"], "26.2", self.objc4)
        seconds, environment = TOOL_MODULE.STDLIB_SECONDS, dict(os.environ)
        self.addCleanup(setattr, TOOL_MODULE, "STDLIB_SECONDS", seconds)
        self.addCleanup(lambda: (os.environ.clear(), os.environ.update(environment)))
        os.environ.update(self.env)
        self.assertGreaterEqual(seconds, 1800, "the standard library is one module of some three hundred sources")
        TOOL_MODULE.STDLIB_SECONDS = 2
        began = time.monotonic()
        self.assertEqual(job.stdlib(), "the standard library of the target was not built: stopped: %s did not end within 2 s"
                         % os.path.join(self.bin, "ninja"))
        self.assertGreaterEqual(time.monotonic() - began, 2)
        self.stopped_stdlib(first)
        os.unlink(os.path.join(self.standin, "stdlib-waiting"))

    def test_a_signal_that_comes_as_the_standard_library_is_built_still_ends_the_job_before_it_keeps_a_copy(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        status, text = self.run_to_end(mark="b", stdlib="stops-the-job")
        self.assertEqual((status, text), (1, "stopped by signal %d; run toolchain/build again to continue" % signal.SIGTERM))
        self.assertEqual(self.built_record(), first)
        self.assertEqual(os.listdir(os.path.join(self.build, "nashi-kept")), ["1"])

    def test_a_tree_of_the_standard_library_configured_from_another_source_is_removed(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        tree = os.path.join(self.build, "nashi-stdlib")
        with open(os.path.join(tree, "CMakeCache.txt"), "w") as f:
            f.write("CMAKE_HOME_DIRECTORY:INTERNAL=/elsewhere/swift\n")
        with open(os.path.join(tree, "stale"), "w") as f:
            f.write("of the other configuration\n")
        self.assertEqual(self.run_to_end(mark="b")[0], 0)
        self.assertFalse(os.path.exists(os.path.join(tree, "stale")))
        self.assertIn("toolchain/build: removing %s: it was configured from /elsewhere/swift, and swift is now built from %s"
                      % (tree, self.copy), self.log_lines())
        self.assertEqual(self.read(tree, "CMakeCache.txt"), "CMAKE_HOME_DIRECTORY:INTERNAL=%s\n" % self.copy)

    def inputs_record(self):
        with open(os.path.join(self.build, "nashi-stdlib", "nashi-inputs.json")) as f:
            return json.load(f)

    def test_the_tree_of_the_standard_library_records_what_ninja_does_not_follow(self):
        self.assertEqual(self.run_to_end("--jobs", "1", mark="a")[0], 0)
        machine, runtime = platform.machine(), os.path.join(self.build, "nashi-objc4", "lib")
        swift, llvm = os.path.join(self.build, "nashi", "swift-linux-" + machine), os.path.join(self.llvm(), "bin")
        record = self.inputs_record()
        self.assertEqual(sorted(record), ["command", "files", "schema"])
        self.assertEqual(record["schema"], 1)
        self.assertEqual(record["command"], [os.path.join(self.bin, "cmake")] + self.calls("stdlib-calls.jsonl")[0]["argv"])
        contents = {os.path.join(swift, "bin", "swiftc"): "#!/bin/sh\n# mark a\n",
                    os.path.join(llvm, "clang"): "#!/bin/sh\n# clang-21 a\n", os.path.join(llvm, "clang++"): "#!/bin/sh\n# clang-21 a\n",
                    os.path.join(llvm, "ld.lld"): "#!/bin/sh\n# lld a\n", os.path.join(llvm, "llvm-ar"): None,
                    os.path.join(runtime, "objcrt.o"): "objcrt a\n", os.path.join(runtime, "libobjc.so"): "libobjc a\n",
                    os.path.join(runtime, "libobjc.so.A"): "libobjc a\n",
                    os.path.join(swift, "lib", "swift", "linux", machine, "libBlocksRuntime.so"): "blocks a\n",
                    os.path.join(swift, "lib", "swift", "linux", machine, "libdispatch.so"): "dispatch a\n"}
        self.assertEqual(sorted(record["files"]), sorted(contents))
        for path, content in contents.items():
            with self.subTest(path=path):
                if content is None:  # the stand-in of the build leaves none
                    self.assertFalse(os.path.lexists(path))
                    self.assertIsNone(record["files"][path])
                    continue
                with open(path, "rb") as f:
                    found = f.read()
                self.assertTrue(found.startswith(content.encode()), found)
                self.assertEqual(record["files"][path], hashlib.sha256(found).hexdigest())

    def test_a_job_whose_compilers_and_link_inputs_are_the_same_builds_on_in_the_tree_of_the_standard_library(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        tree, record = os.path.join(self.build, "nashi-stdlib"), self.inputs_record()
        with open(os.path.join(tree, "of-the-first-job"), "w") as f:
            f.write("an output ninja need not make again\n")
        self.assertEqual(self.run_to_end(mark="a", **{"stdlib-keeps": True})[0], 0)
        self.assertTrue(os.path.exists(os.path.join(tree, "of-the-first-job")))
        self.assertEqual(self.inputs_record(), record)
        self.assertEqual([line for line in self.log_lines() if "removing" in line], [])
        self.assertEqual(len(self.calls("stdlib-calls.jsonl")), 4)

    def test_a_job_whose_compiler_or_link_input_changed_builds_the_standard_library_whole(self):
        """ninja finds nothing to do when only a compiler or a flag of the link changed (the
        stand-in with `stdlib-keeps`), so the library of the job before would be installed again.
        """
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        machine, tree, number = platform.machine(), os.path.join(self.build, "nashi-stdlib"), 1
        runtime, llvm = os.path.join(self.build, "nashi-objc4", "lib"), os.path.join(self.llvm(), "bin")
        swift = os.path.join(self.build, "nashi", "swift-linux-" + machine)
        blocks = os.path.join(swift, "lib", "swift", "linux", machine, "libBlocksRuntime.so")
        inputs = (("swiftc", [os.path.join(swift, "bin", "swiftc")]),
                  ("clang-21", [os.path.join(llvm, "clang"), os.path.join(llvm, "clang++")]),
                  ("lld", [os.path.join(llvm, "ld.lld")]),
                  ("objcrt", [os.path.join(runtime, "objcrt.o")]),
                  ("libobjc", [os.path.join(runtime, "libobjc.so"), os.path.join(runtime, "libobjc.so.A")]),
                  ("blocks", [blocks]), ("dispatch", [self.host_library("libdispatch.so")]))
        marks = {"mark-" + name: "a" for name, changed in inputs}  # every other input stays as the first job left it
        for name, changed in inputs:
            with self.subTest(changed=name):
                number, mark = number + 1, "of-" + name
                before = self.inputs_record()
                with open(os.path.join(tree, "stale"), "w") as f:
                    f.write("of the job before\n")
                marks["mark-" + name] = mark
                self.assertEqual(self.run_to_end(mark=mark, **dict(marks, **{"stdlib-keeps": True}))[0], 0)
                self.assertIn("toolchain/build: removing %s: what it was built from differs: %s" % (tree, ", ".join(sorted(changed))),
                              self.log_lines())
                self.assertFalse(os.path.exists(os.path.join(tree, "stale")))
                record = self.inputs_record()
                self.assertEqual(sorted(path for path in record["files"] if record["files"][path] != before["files"][path]),
                                 sorted(changed))
                for home in (self.tree_stdlib(), self.stdlib_of(number)):
                    for file in TOOL_MODULE.stdlib_files(machine):
                        self.assertEqual(self.read(home, file), "%s %s\n" % (file, mark))

    def test_a_tree_of_the_standard_library_without_a_record_or_of_another_configuration_is_removed(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        tree = os.path.join(self.build, "nashi-stdlib")
        path, record = os.path.join(tree, "nashi-inputs.json"), self.inputs_record()

        def write(text):
            with open(path, "w") as f:
                f.write(text)

        none = "it has no record of what it was built from"
        cases = [("absent", lambda: os.unlink(path), none), ("no JSON", lambda: write("{"), none),
                 ("no object", lambda: write("[]"), none), ("no files", lambda: write(json.dumps({"schema": 1})), none),
                 ("a link", lambda: (os.unlink(path), os.symlink(os.path.join(self.standin, "elsewhere.json"), path)), none),
                 ("another option", lambda: write(json.dumps(dict(record, command=record["command"] + ["-DMORE=1"]))),
                  "what it was built from differs: the configuration"),
                 ("another schema", lambda: write(json.dumps(dict(record, schema=0))), "what it was built from differs: the configuration")]
        with open(os.path.join(self.standin, "elsewhere.json"), "w") as f:
            json.dump(record, f)
        for index, (name, change, reason) in enumerate(cases):
            with self.subTest(record=name):
                change()
                with open(os.path.join(tree, "stale"), "w") as f:
                    f.write("of the job before\n")
                mark = "n%d" % index
                self.assertEqual(self.run_to_end(mark="a", **{"mark-stdlib": mark, "stdlib-keeps": True})[0], 0)
                self.assertIn("toolchain/build: removing %s: %s" % (tree, reason), self.log_lines())
                self.assertFalse(os.path.exists(os.path.join(tree, "stale")))
                self.assertFalse(os.path.islink(path))
                self.assertEqual(self.inputs_record(), record)
                self.assertEqual(self.read(self.tree_stdlib(), "libswiftCore.so"), "libswiftCore.so %s\n" % mark)

    def test_a_directory_of_the_standard_library_of_another_kind_refuses_a_start(self):
        os.makedirs(self.build)
        with open(os.path.join(self.build, "nashi-stdlib"), "w") as f:
            f.write("a file\n")
        self.assertIn("%s is not a directory; move it away" % os.path.join(self.build, "nashi-stdlib"), self.refused())

    def test_a_toolchain_directory_whose_path_cmake_cannot_be_given_is_refused(self):
        for name in ("with space", "semi;colon", "quo'te", "dol$lar"):
            with self.subTest(name=name):
                root = os.path.join(self.dir, name)
                shutil.copytree(self.template, root, symlinks=True)
                error = self.refused(env=dict(self.env, NASHI_TOOLCHAIN_DIR=root))
                self.assertIn("has a character that cannot be passed to the configuration of the standard library", error)
                self.assertFalse(os.path.exists(os.path.join(root, "build")))

    def test_a_record_without_a_standard_library_or_a_copy_without_its_files_gives_none(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        machine = platform.machine()
        self.assertEqual(TOOL_MODULE.good_stdlib(self.build), (self.kept(1), machine + "-nashi-linux-gnu"))
        record, path = self.built_record(), os.path.join(self.build, "nashi-built.json")
        for changed in ({key: value for key, value in record.items() if key != "stdlib"}, dict(record, stdlib=self.tree_stdlib()),
                        dict(record, stdlib=None)):
            with open(path, "w") as f:
                json.dump(changed, f)
            with self.assertRaises(TOOL_MODULE.Failed) as raised:
                TOOL_MODULE.good_stdlib(self.build)
            self.assertIn("before it built the standard library of the target", str(raised.exception))
        with open(path, "w") as f:
            json.dump(record, f)
        for name in TOOL_MODULE.stdlib_files(machine) + ["libobjc.so", machine + "/libBlocksRuntime.so", "libdispatch.so",
                                                         machine + "/libdispatch.so"] + self.overlay_names():
            with self.subTest(name=name):
                target = os.path.join(self.stdlib_of(1), name)
                os.rename(target, target + ".away")
                with self.assertRaises(TOOL_MODULE.Failed) as raised:
                    TOOL_MODULE.good_stdlib(self.build)
                self.assertIn("has no file %s" % name, str(raised.exception))
                os.rename(target + ".away", target)
        for name in DISPATCH_HEADERS + ["dispatch/module.modulemap"]:
            with self.subTest(name=name):
                target = os.path.join(os.path.dirname(self.stdlib_of(1)), name)
                os.rename(target, target + ".away")
                with self.assertRaises(TOOL_MODULE.Failed) as raised:
                    TOOL_MODULE.good_stdlib(self.build)
                self.assertIn("has no file ../%s beside it" % name, str(raised.exception))
                os.rename(target + ".away", target)
        self.assertEqual(TOOL_MODULE.good_stdlib(self.build), (self.kept(1), machine + "-nashi-linux-gnu"))

    def test_a_job_builds_the_runtime_with_the_built_clang_and_installs_objcrt_where_the_driver_looks(self):
        self.assertEqual(self.run_to_end("--jobs", "1", mark="a")[0], 0)
        (call,) = self.calls("runtime-calls.jsonl")
        self.assertEqual(call["argv"], ["--clang", os.path.join(self.llvm(), "bin", "clang"),
                                        "--out", os.path.join(self.build, "nashi-objc4"), "--jobs", "1"])
        self.assertEqual(call["cwd"], self.build)
        self.assertIn("standin runtime: good", self.log_lines())
        place = os.path.join("lib", "swift", "nashi", platform.machine(), "objcrt.o")
        tree = os.path.join(self.build, "nashi", "swift-linux-" + platform.machine())
        first = os.path.dirname(os.path.dirname(self.kept(1)))
        self.assertEqual((self.read(tree, place), self.read(first, place)), ("objcrt a\n", "objcrt a\n"))
        self.assertEqual(sorted(os.listdir(os.path.dirname(os.path.join(tree, place)))),
                         sorted(["libBlocksRuntime.so", "libdispatch.so", "libobjc.so", "libobjc.so.A", "objcrt.o", "swiftrt.o",
                                 "glibc.modulemap", "SwiftGlibc.h"]
                                + ["libswift%s.so" % ("Core" if module == "Swift" else module) for module in MODULES]
                                + ["libswiftDispatch.so"]))
        # A compiler that fails its hello-world gets no runtime, and the copy keeps the object it had.
        self.assertEqual(self.run_to_end(mark="b", swiftc="wrong")[0], 1)
        self.assertEqual(len(self.calls("runtime-calls.jsonl")), 1)
        self.assertEqual((self.read(tree, place), self.read(first, place)), ("objcrt a\n", "objcrt a\n"))
        self.assertEqual(self.run_to_end(mark="c")[0], 0)
        self.assertEqual(len(self.calls("runtime-calls.jsonl")), 2)
        second = os.path.dirname(os.path.dirname(self.kept(2)))
        self.assertEqual((self.read(tree, place), self.read(first, place), self.read(second, place)),
                         ("objcrt c\n", "objcrt a\n", "objcrt c\n"))

    def test_the_kept_clang_has_a_configuration_file_for_each_nashi_triple_and_the_clang_of_the_tree_has_none(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        clang = self.clang_of(1)
        self.assertEqual(self.built_record()["clang"], clang)
        self.assertEqual(TOOL_MODULE.good_clang(self.build), clang)
        machine = platform.machine()
        self.assertIn(machine, ("aarch64", "x86_64"))
        head = ("# Written by toolchain/build: what clang needs for the Nashi target (toolchain/README.md).\n"
                "-fobjc-runtime=ios-%s\n" % test_target.oracle_ios_version())
        link = "$<CFGDIR>/../lib/swift/nashi/%s/objcrt.o\n$-l:libobjc.so\n$-Wl,-z,nostart-stop-gc\n" % machine
        expected = {"%s-nashi-linux-gnu.cfg" % written: head + (link if arch == machine else "")
                    for written, arch in (("aarch64", "aarch64"), ("arm64", "aarch64"), ("x86_64", "x86_64"))}
        self.assertEqual(TOOL_MODULE.NASHI_TRIPLES, {name[:-len(".cfg")]: arch for name, arch in
                                                     (("aarch64-nashi-linux-gnu.cfg", "aarch64"), ("arm64-nashi-linux-gnu.cfg", "aarch64"),
                                                      ("x86_64-nashi-linux-gnu.cfg", "x86_64"))})
        directory = os.path.dirname(clang)
        self.assertEqual({name: self.read(directory, name) for name in os.listdir(directory) if name.endswith(".cfg")}, expected)
        # What <CFGDIR> stands for is the directory of the file, so the object named is the copy's own.
        self.assertEqual(self.read(directory, "..", "lib", "swift", "nashi", machine, "objcrt.o"), "objcrt a\n")
        for top, names, files in os.walk(os.path.join(self.build, "nashi")):
            self.assertEqual([name for name in files if name.endswith(".cfg")], [], top)
        self.assertEqual([os.readlink(os.path.join(directory, name)) for name in ("clang", "clang++", "ld.lld")],
                         ["clang-21", "clang-21", "lld"])
        for name in ("clang-21", "lld"):
            self.assertFalse(os.path.islink(os.path.join(directory, name)))
            self.assertTrue(os.access(os.path.join(directory, name), os.X_OK))
        self.assertEqual((self.mark(clang), self.mark(os.path.join(directory, "ld.lld"))), ("# clang-21 a", "# lld a"))
        self.assertEqual(self.read(directory, "..", "lib", "clang", "21", "include", "stdarg.h"), "resource a\n")
        # A later job changes the tree, and the copy is as it was.
        self.assertEqual(self.run_to_end(mark="b", swiftc="wrong")[0], 1)
        self.assertEqual(self.mark(os.path.join(self.llvm(), "bin", "clang")), "# clang-21 b")
        self.assertEqual((self.mark(clang), self.mark(os.path.join(directory, "ld.lld"))), ("# clang-21 a", "# lld a"))
        self.assertEqual(self.read(directory, "..", "lib", "clang", "21", "include", "stdarg.h"), "resource a\n")
        self.assertEqual(TOOL_MODULE.good_clang(self.build), clang)

    def test_a_runtime_that_is_not_built_ends_the_job_with_exit_1_and_the_last_good_build_stays(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        built = os.path.join(self.build, "nashi-objc4", "lib", "objcrt.o")
        left_none = "%s ended with status 0 but left no objcrt.o at %s" % (self.objc4, built)
        for plan, text in (({"runtime": "fails"}, "the Objective-C runtime was not built: %s ended with status 1" % self.objc4),
                           ({"runtime": "none"}, left_none), ({"runtime": "empty"}, left_none), ({"runtime": "directory"}, left_none),
                           ({"clang-21": "none"}, "the build ended with status 0 but left no clang at %s"
                            % os.path.join(self.llvm(), "bin", "clang"))):
            with self.subTest(plan=plan):
                self.assertEqual(self.run_to_end(mark="b", **plan), (1, text))
                self.assertEqual(self.built_record(), first)
                self.assertEqual(self.to_try(), (self.kept(1), None))
                self.assertEqual(TOOL_MODULE.good_clang(self.build), self.clang_of(1))
                self.assertEqual(os.listdir(os.path.join(self.build, "nashi-kept")), ["1"])
        self.assertIn("standin runtime: fails", self.log_lines())
        self.assertEqual(len(self.calls("runtime-calls.jsonl")), 5, "the runtime was built without a clang to build it with")
        self.assertEqual(self.run_to_end(mark="c")[0], 0)
        self.assertEqual(TOOL_MODULE.good_clang(self.build), self.clang_of(2))

    # The runtime build is watched as the compiler build is: a signal, the disk, and its time.

    def stopped_runtime(self, first):
        """What must hold after a job whose runtime build was stopped; the call of that build."""
        call = self.calls("runtime-calls.jsonl")[-1]
        self.assertFalse(alive(call["pid"]), "the runtime build outlived its job")
        self.assertFalse(alive(call["child"]), "a child of the runtime build outlived its job")
        self.assertEqual(self.built_record(), first)
        self.assertEqual(os.listdir(os.path.join(self.build, "nashi-kept")), ["1"])
        self.assertEqual(TOOL_MODULE.good_clang(self.build), self.clang_of(1))
        # What the stopped build was to leave is not there, and not installed.
        self.assertEqual(self.read(self.build, "nashi-objc4", "lib", "objcrt.o"), "objcrt a\n")
        self.assertEqual(self.read(self.build, "nashi", "swift-linux-" + platform.machine(), "lib", "swift", "nashi",
                                   platform.machine(), "objcrt.o"), "objcrt a\n")
        os.unlink(os.path.join(self.standin, "runtime-waiting"))
        return call

    def at_the_runtime(self):
        """Start a job on a tree of one good build and wait until its runtime build waits at the gate; the job's pid."""
        self.plan(mark="b", **{"runtime-child": True})
        self.put("runtime-gate")
        pid = self.start()
        self.wait(lambda: os.path.exists(os.path.join(self.standin, "runtime-waiting")), "the runtime build to start")
        return pid

    def test_a_job_told_to_stop_during_the_runtime_build_ends_that_build_and_the_last_good_build_stays(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        for number in (signal.SIGTERM, signal.SIGINT):
            with self.subTest(signal=number):
                pid = self.at_the_runtime()
                os.kill(pid, number)
                code, line = self.finish()
                self.assertEqual(code, 1, line)
                self.assertEqual(self.exit_line()[::2], (1, "the Objective-C runtime was not built: stopped by signal %d; "
                                                         "run toolchain/build again to continue" % number))
                call = self.stopped_runtime(first)
                self.assertEqual(call["job"], pid)
        os.unlink(os.path.join(self.standin, "runtime-gate"))
        self.assertEqual(self.run_to_end(mark="c")[0], 0)
        self.assertEqual(TOOL_MODULE.good_clang(self.build), self.clang_of(2))

    def test_the_runtime_build_runs_in_a_session_of_its_own_under_the_limits_of_the_compiler_build(self):
        self.assertEqual(self.run_to_end("--jobs", "1")[0], 0)
        (call,) = self.calls("runtime-calls.jsonl")
        self.assertEqual(call["session"], call["pid"])
        self.assertEqual(call["job-session"], call["job"])
        self.assertNotEqual(call["session"], call["job-session"])
        if not scope_available():
            self.skipTest("no systemd user scope on this machine: harness/limited falls back to ulimit")
        self.assertEqual(call["limits"], self.calls()[0]["limits"])
        self.assertRegex(call["limits"]["memory.max"] or "", r"\A[0-9]+\Z")

    def test_a_runtime_build_is_stopped_when_less_than_a_tenth_of_the_disk_is_free(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        self.at_the_runtime()
        self.df(1000, 99)
        code, line = self.finish()
        self.assertEqual(code, 1, line)
        status, size, text = self.exit_line()
        self.assertEqual(status, 1)
        self.assertRegex(text, r"\Athe Objective-C runtime was not built: stopped: 99 of 1000 bytes of the disk are available, less than 10%")
        self.stopped_runtime(first)

    def test_a_runtime_build_that_does_not_end_in_its_time_is_ended_with_every_process_of_it(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        self.plan(mark="b", **{"runtime-child": True})
        self.put("runtime-gate")
        log = os.open(self.log, os.O_RDWR | os.O_APPEND)
        lock = os.open(os.path.join(self.build, "nashi-build.lock"), os.O_RDWR)
        self.addCleanup(os.close, log)
        self.addCleanup(os.close, lock)
        os.pwrite(lock, b"%d\n" % os.getpid(), 0)
        job = TOOL_MODULE.Job(self.root, self.build, log, lock, 1, first["sources"], "26.2", self.objc4)
        seconds, environment = TOOL_MODULE.RUNTIME_SECONDS, dict(os.environ)
        self.addCleanup(setattr, TOOL_MODULE, "RUNTIME_SECONDS", seconds)
        self.addCleanup(lambda: (os.environ.clear(), os.environ.update(environment)))
        os.environ.update(self.env)
        self.assertGreaterEqual(seconds, 600, "the runtime is built from some sixty sources")
        TOOL_MODULE.RUNTIME_SECONDS = 2
        began = time.monotonic()
        self.assertEqual(job.runtime(), "the Objective-C runtime was not built: stopped: %s did not end within 2 s" % self.objc4)
        self.assertGreaterEqual(time.monotonic() - began, 2)
        self.stopped_runtime(first)

    def test_a_signal_that_comes_as_the_runtime_build_ends_still_ends_the_job_before_it_keeps_a_copy(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        status, text = self.run_to_end(mark="b", runtime="stops-the-job")
        self.assertEqual(status, 1, text)
        self.assertRegex(text, r"(\A|: )stopped by signal %d; run toolchain/build again to continue\Z" % signal.SIGTERM)
        self.assertEqual(self.built_record(), first)
        self.assertEqual(os.listdir(os.path.join(self.build, "nashi-kept")), ["1"])
        self.assertEqual(self.run_to_end(mark="c")[0], 0)
        self.assertEqual(self.built_record()["kept"], self.kept(2))

    def test_a_tree_without_the_linker_ends_the_job_with_exit_3_and_the_last_good_build_stays(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        first = self.built_record()
        status, text = self.run_to_end(mark="b", lld="none")
        self.assertEqual(status, 3, text)
        self.assertIn("cannot keep a copy of the compiler in %s: " % os.path.join(self.build, "nashi-kept"), text)
        self.assertIn("ld.lld", text)
        self.assertEqual(self.built_record(), first)
        self.assertEqual(TOOL_MODULE.good_clang(self.build), self.clang_of(1))

    def test_a_runtime_directory_of_another_kind_refuses_a_start_and_is_left_as_it_is(self):
        self.assertEqual(self.run_to_end()[0], 0)
        path, elsewhere = os.path.join(self.build, "nashi-objc4"), os.path.join(self.dir, "elsewhere")
        os.rename(path, elsewhere)
        for make in (lambda: os.symlink(elsewhere, path), lambda: os.symlink(elsewhere + "-absent", path),
                     lambda: os.mkfifo(path), lambda: open(path, "w").close()):
            with self.subTest():
                make()
                self.assertIn("%s is not a directory; move it away" % path, self.refused())
                self.assertEqual(os.listdir(elsewhere), ["lib"])
                os.unlink(path)
        self.assertEqual(len(self.calls("runtime-calls.jsonl")), 1)
        self.assertEqual(self.run_to_end()[0], 0)

    def test_a_program_that_cannot_build_the_runtime_is_refused_before_anything_is_started(self):
        def absent(path):
            pass

        def not_executable(path):
            with open(path, "w") as f:
                f.write("#!/bin/sh\nexit 0\n")

        def directory(path):
            os.mkdir(path)

        for make in (absent, not_executable, directory):
            with self.subTest(case=make.__name__):
                self.objc4 = os.path.join(self.dir, "objc4-" + make.__name__)
                make(self.objc4)
                self.assertIn("%s, which builds the Objective-C runtime, is not an executable file" % self.objc4, self.refused())
                self.assertFalse(os.path.exists(self.build))
        self.assertTrue(os.access(TOOL_MODULE.OBJC4_BUILD, os.X_OK), "the program the tool runs by default")

    def test_the_version_of_the_pinned_runtime_is_read_from_the_oracle_environment_or_refused(self):
        self.assertEqual(TOOL_MODULE.ios_version(), test_target.oracle_ios_version())
        path = os.path.join(self.dir, "ORACLE_ENV.json")
        for text, version in (('{"runtime": {"version": "26.2"}}', "26.2"), ('{"runtime": {"version": "9.0"}}', "9.0")):
            with open(path, "w") as f:
                f.write(text)
            self.assertEqual(TOOL_MODULE.ios_version(path), version)
        for text in ("", "not json", "[]", "{}", '{"runtime": "26.2"}', '{"runtime": {}}', '{"runtime": {"version": 26.2}}',
                     '{"runtime": {"version": "26"}}', '{"runtime": {"version": "26.2.1"}}', '{"runtime": {"version": "26.2\\n"}}',
                     '{"runtime": {"version": "0.2"}}', '{"runtime": {"version": "26.2 -fobjc-runtime=gnustep"}}',
                     '{"runtime": {"version": null}}'):
            with self.subTest(text=text):
                with open(path, "w") as f:
                    f.write(text)
                with self.assertRaisesRegex(TOOL_MODULE.Failed, "the version of the pinned runtime"):
                    TOOL_MODULE.ios_version(path)
        with self.assertRaisesRegex(TOOL_MODULE.Failed, "cannot read the version of the pinned runtime"):
            TOOL_MODULE.ios_version(os.path.join(self.dir, "absent.json"))

    def test_a_record_without_a_clang_or_a_copy_without_its_files_gives_no_clang(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        clang, record = self.clang_of(1), self.built_record()
        path = os.path.join(self.build, "nashi-built.json")
        configuration = os.path.join(os.path.dirname(clang), "x86_64-nashi-linux-gnu.cfg")

        def without_configuration():
            os.rename(configuration, configuration + ".away")
            return lambda: os.rename(configuration + ".away", configuration)

        def configuration_is_a_directory():
            os.rename(configuration, configuration + ".away")
            os.mkdir(configuration)
            return lambda: (os.rmdir(configuration), os.rename(configuration + ".away", configuration))

        def without_the_program():
            program = os.path.join(os.path.dirname(clang), "clang-21")
            os.rename(program, program + ".away")
            return lambda: os.rename(program + ".away", program)

        def record_of(changed):
            def change():
                with open(path, "w") as f:
                    json.dump(changed, f)

                def restore():
                    with open(path, "w") as f:
                        json.dump(record, f)
                return restore
            return change

        for change, said in ((without_configuration, "has no configuration file %s" % configuration),
                             (configuration_is_a_directory, "has no configuration file %s" % configuration),
                             (without_the_program, "names the clang %s, which is not there" % clang),
                             (record_of({k: v for k, v in record.items() if k != "clang"}), "before it kept a clang for the target"),
                             (record_of(dict(record, clang=os.path.join(self.llvm(), "bin", "clang"))),
                              "before it kept a clang for the target")):
            with self.subTest(said=said):
                restore = change()
                with self.assertRaises(TOOL_MODULE.Failed) as raised:
                    TOOL_MODULE.good_clang(self.build)
                self.assertIn(said, str(raised.exception))
                restore()
                self.assertEqual(TOOL_MODULE.good_clang(self.build), clang)

    def test_a_copy_kept_for_a_record_of_the_tool_before_it_kept_copies_holds_no_clang(self):
        self.assertEqual(self.run_to_end(mark="a")[0], 0)
        self.strip_kept()
        self.assertEqual(self.run_to_end(mark="b", swiftc="wrong")[0], 1)
        self.assertEqual(self.built_record()["kept"], self.kept(1))
        self.assertNotIn("clang", self.built_record())
        self.assertEqual(sorted(os.listdir(os.path.dirname(self.kept(1)))), ["swiftc"])
        with self.assertRaisesRegex(TOOL_MODULE.Failed, "before it kept a clang for the target"):
            TOOL_MODULE.good_clang(self.build)

    def test_the_users_git_configuration_and_environment_do_not_reach_the_copy(self):
        home = os.path.join(self.dir, "home")
        os.mkdir(home)
        with open(os.path.join(home, ".gitconfig"), "w") as f:
            f.write("[core]\n\tautocrlf = true\n\thooksPath = %s\n[user]\n\tname = Somebody\n\temail = s@example.invalid\n"
                    "[commit]\n\tgpgsign = true\n" % os.path.join(self.dir, "no-hooks"))
        self.assertEqual(self.run_to_end()[0], 0)
        plain = self.record()["head"]
        shutil.rmtree(self.copy)
        self.env = dict(self.env, HOME=home, GIT_COMMITTER_NAME="Other", GIT_COMMITTER_DATE="2001-01-01T00:00:00Z",
                        GIT_DIR=os.path.join(self.dir, "nowhere"), GIT_WORK_TREE=self.dir)
        self.assertEqual(self.run_to_end()[0], 0)
        self.assertEqual(self.record()["head"], plain)
        self.assertEqual(self.readme(), "swift\none two\n")

    def test_the_real_series_is_well_formed(self):
        series = TOOL_MODULE.series(os.path.join(ROOT, "toolchain", "patches"))
        self.assertEqual(sorted(series), ["swift", DISPATCH])
        for repository in series:
            self.assertTrue(series[repository])
            for name, path, digest in series[repository]:
                self.assertEqual(os.path.dirname(path), os.path.join(ROOT, "toolchain", "patches", repository))
                self.assertEqual(digest, self.digest(path))

    # Which compilers test_target.py tries: those built from a series that begins with the tree's.

    def built(self, series):
        """Build from the series `series` of the pool; (the record of the compiler, its path)."""
        self.use(*self.pool[series])
        self.assertEqual(self.run_to_end()[0], 0)
        with open(os.path.join(self.build, "nashi-built.json")) as f:
            return json.load(f), TOOL_MODULE.compiler_path(self.build)

    def unusable(self, built, swiftc, series, pin=None):
        return test_target.unusable(TOOL_MODULE, built, swiftc, pin or self.record_base(), os.path.dirname(self.use(*self.pool[series])))

    def test_a_compiler_built_from_the_series_of_the_tree_is_tried(self):
        for series in ("two", "three", "solo"):
            with self.subTest(series=series):
                self.assertIsNone(self.unusable(*self.built(series), series))

    def test_a_compiler_built_from_a_longer_series_that_begins_with_the_trees_is_tried(self):
        built, swiftc = self.built("three")
        self.assertEqual(len(built["sources"]["swift"]["patches"]), 3)
        self.assertNotEqual(self.digest(self.pool["two"][0]), self.digest(self.pool["three"][0]))
        self.assertIsNone(self.unusable(built, swiftc, "two"))

    def test_a_compiler_built_from_a_shorter_or_another_series_is_not_tried(self):
        built, swiftc = self.built("two")
        self.assertIn("does not begin with the series of this tree", self.unusable(built, swiftc, "three"))
        self.assertIn("does not begin with the series of this tree", self.unusable(built, swiftc, "solo"))
        built, swiftc = self.built("solo")
        self.assertIn("does not begin with the series of this tree", self.unusable(built, swiftc, "two"))
        # The same names in the same places, and another change in the first of them.
        with open(self.pool["solo"][0]) as f:
            text = f.read().replace("Subject: [PATCH] ", "Subject: [PATCH 1/3] ")
        built, swiftc = self.built("three")
        swift = self.use(*self.pool["three"])
        with open(os.path.join(swift, os.path.basename(self.pool["three"][0])), "w") as f:
            f.write(text)
        self.assertIn("does not begin with the series of this tree",
                      test_target.unusable(TOOL_MODULE, built, swiftc, self.record_base(), os.path.dirname(swift)))

    def test_a_record_of_another_pin_compiler_or_schema_is_not_tried(self):
        built, swiftc = self.built("two")
        self.assertIsNone(self.unusable(built, swiftc, "two"))
        self.assertIn("and the pin is " + "0" * 40, self.unusable(built, swiftc, "two", pin="0" * 40))
        self.assertIn("is not the record of", self.unusable(built, swiftc + "x", "two"))
        self.assertIn("is not the record of", self.unusable(dict(built, schema=2), swiftc, "two"))
        self.assertIn("is not the record of", self.unusable([], swiftc, "two"))
        # The series of libdispatch, whose overlay the job builds, is held to the tree's as swift's is.
        alone = dict(built, sources={"swift": built["sources"]["swift"]})
        self.assertIn("built without the series of %s that this tree has" % DISPATCH, self.unusable(alone, swiftc, "two"))
        other = json.loads(json.dumps(built))
        other["sources"][DISPATCH]["patches"][0]["sha256"] = "0" * 64
        self.assertIn("of %s, which does not begin with the series of this tree" % DISPATCH, self.unusable(other, swiftc, "two"))

    def test_renumbered_gives_the_bytes_git_writes_for_a_series_of_that_length(self):
        work = os.path.join(self.dir, "ten")
        real_git("clone", "-q", os.path.join(self.root, "swift"), work)
        for number in range(1, 11):
            with open(os.path.join(work, "README"), "a") as f:
                f.write("line %d\n" % number)
            real_git("commit", "-q", "-m", "fixture: add line %d\n\nThe one purpose of this change." % number, "--", "README", cwd=work)
        files = {}
        for count in (1, 2, 10):
            out = os.path.join(self.dir, "ten-%d" % count)
            real_git("format-patch", "-q", "--zero-commit", "--no-signature", "-o", out, "HEAD~10..HEAD~%d" % (10 - count), cwd=work)
            files[count] = []
            for name in sorted(os.listdir(out)):
                with open(os.path.join(out, name), "rb") as f:
                    files[count].append((name, f.read()))
            self.assertEqual(len(files[count]), count)
        self.assertIn(b"Subject: [PATCH] fixture", files[1][0][1])
        self.assertIn(b"Subject: [PATCH 01/10] fixture", files[10][0][1])
        for short in (1, 2, 10):
            for long in (1, 2, 10):
                for index in range(min(short, long)):
                    with self.subTest(short=short, long=long, index=index):
                        self.assertEqual(files[short][index][0], files[long][index][0])
                        self.assertEqual(TOOL_MODULE.renumbered(files[short][index][1], long), files[long][index][1])
        with self.assertRaises(TOOL_MODULE.Failed):
            TOOL_MODULE.renumbered(b"From x\n\nno subject\n", 2)

    def test_the_real_series_is_what_renumbered_gives_for_its_own_length(self):
        for repository, series in TOOL_MODULE.series(os.path.join(ROOT, "toolchain", "patches")).items():
            for name, path, digest in series:
                with open(path, "rb") as f:
                    content = f.read()
                self.assertEqual(TOOL_MODULE.renumbered(content, len(series)), content, name)


def load_tests(loader, tests, pattern):
    """`make check` runs this file: the tests of the compiler's target and of the Objective-C runtime come with it."""
    tests.addTests(loader.loadTestsFromModule(test_target))
    tests.addTests(loader.loadTestsFromModule(test_objc4))
    tests.addTests(loader.loadTestsFromModule(test_messengers))
    tests.addTests(loader.loadTestsFromModule(test_objc_metadata))
    tests.addTests(loader.loadTestsFromModule(test_stdlib))
    tests.addTests(loader.loadTestsFromModule(test_dispatch))
    tests.addTests(loader.loadTestsFromModule(test_acceptance))
    tests.addTests(loader.loadTestsFromModule(test_rebase))
    return tests


if __name__ == "__main__":
    unittest.main()
