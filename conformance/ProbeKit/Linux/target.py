#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Builds ProbeKit and the Linux probe host for the Nashi target and runs ProbeKit's self-probes
in that host: the third step of a build (tools/build), which alone starts this tool.

    conformance/ProbeKit/Linux/target.py --flags <file> --out <dir> [--kit <dir>] [--timeout <seconds>]

--flags is the flags.json (version 1, the format of Sources/ObjCRuntime/build-frameworks) that the
second step of the build left: the compilers, the triple, and the flags to compile against the
modules of Sources/ and to link and run with them. --kit is the directory of ProbeKit, by default
the one this tool lies in. --timeout is the whole number of seconds one compiler command may
take, from 1 to 86400 (default 900).

Source sets
-----------
Every file of <kit>/Sources belongs to one set of SETS below, and TARGET_SETS names the sets that
are built for the target; a set that is left out waits for what WAITS says of it. The sets and
how the core finds one missing are stated in ../README.md ("Source sets"). A file of Sources
that no set names, a named file that is missing, and an entry that is no regular file *.swift
fail the step: nothing is built or left out unseen.

What is built, into --out, which is created or emptied of what an earlier run of this tool made:

    include/ProbeKit.swiftmodule, lib/libProbeKit.so        the sets of TARGET_SETS
    stage/                                                  Stage/Stage.swift, the self-probes and
                                                            their table (tools/gen-registry), and
                                                            below include/ and lib/ the module
                                                            ProbeStage made of them
    bin/ProbeHost                                           Host/main.swift
    bin/Info.plist                                          the host bundle identifier
    self-check/                                             the launches of the self-probes
    flags.json                                              --flags with the search paths of
                                                            ProbeKit added, written last

Then the host runs the self-probes of SelfProbes/ as the runner's self-check does in every run
(README.md, "Self-check"; runner.Runner.self_check), in the time zone oracle/ORACLE_ENV.json pins,
and each must end as it was written to. A self-probe that needs a set that is left out
(PROBE_SETS) is not staged. No probe of conformance/probes is built or judged here.

Exit status: 0; 1 when an input is not what is expected, a compiler failed, or a self-probe did
not end as written; 2 for a wrong command line. What failed is on standard error after
`target.py: error: `, and what the compilers say is passed on as they say it.
"""
import argparse
import json
import os
import plistlib
import shutil
import stat
import subprocess
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path.insert(0, HERE)
import runner  # noqa: E402

FAILED = 1
SETS = {
    "core": ("JSONValue.swift", "Lock.swift", "Parts.swift", "Recorder.swift", "Registry.swift", "Snapshot.swift"),
    "geometry": ("JSONGeometry.swift",),
    "objects": ("JSONObjects.swift",),
    "run-loop": ("ProbeRunLoop.swift", "VirtualClock.swift"),
    "uikit": ("UIKitSnapshot.swift",),
    # No file of ProbeKit: what the self-probe run_loop needs beside the run-loop set.
    "main-queue": (),
}
TARGET_SETS = ("core", "run-loop")
# What each set that is left out waits for in Nashi's Foundation and UIKit for the target.
WAITS = {
    "geometry": "the types CGFloat, CGPoint, CGSize and CGRect",
    "objects": "the classes NSNull, NSNumber and NSDictionary",
    "uikit": "the classes of UIKit",
    "main-queue": "the module Dispatch and the classes Thread and NSLock",
}
# The self-probes that need a set beside the core.
PROBE_SETS = {"run_loop": "main-queue"}
SWIFT_VERSION = "6"  # the language mode of the package, as in tools/build
MARKER = ".nashi-probekit-target"
FLAGS_KEYS = {"version": int, "triple": str, "swiftc": str, "clang": str, "swiftc_flags": list, "clang_flags": list, "link_flags": list}
TIMEOUT_LIMIT = 86400
# Where what this tool and its commands say goes: None is this tool's own standard output. The tests set it.
OUTPUT = None


class Failed(Exception):
    pass


def read_flags(path):
    """A flags.json of version 1."""
    try:
        flags = runner.strict_json(runner.read_regular(path, path), path)
    except ValueError as error:
        raise Failed(str(error))
    if not isinstance(flags, dict) or set(flags) != set(FLAGS_KEYS) or flags["version"] != 1 \
            or any(type(flags[key]) is not kind for key, kind in FLAGS_KEYS.items()) \
            or not all(flags[key] for key in ("triple", "swiftc", "clang")) \
            or not all(isinstance(flag, str) and flag for key in FLAGS_KEYS if FLAGS_KEYS[key] is list for flag in flags[key]):
        raise Failed("%s is not a flags.json of version 1" % path)
    return flags


def say(text):
    if OUTPUT is None:
        print(text, flush=True)


def left_out():
    return sorted(name for name in SETS if name not in TARGET_SETS)


def set_sources(kit):
    """The sources of the sets built for the target. Every entry of <kit>/Sources must be a
    regular file that exactly one set names, and every named file must be there."""
    directory = os.path.join(kit, "Sources")
    named = [name for files in SETS.values() for name in files]
    twice = sorted({name for name in named if named.count(name) > 1})
    if twice:
        raise Failed("more than one source set names %s" % ", ".join(twice))
    if not set(TARGET_SETS) <= set(SETS) or set(WAITS) != set(left_out()) or not set(PROBE_SETS.values()) <= set(SETS):
        raise Failed("TARGET_SETS, WAITS and PROBE_SETS do not fit SETS")
    try:
        entries = sorted(os.listdir(directory))
    except OSError as error:
        raise Failed("%s: %s" % (directory, error.strerror))
    for name in entries:
        path = os.path.join(directory, name)
        if name not in named:
            raise Failed("%s belongs to no source set; name it in SETS of conformance/ProbeKit/Linux/target.py" % path)
        mode = os.lstat(path).st_mode
        if not stat.S_ISREG(mode):
            raise Failed("%s is %s, not a regular file" % (path, runner.kind_of(mode)))
    missing = sorted(set(named) - set(entries))
    if missing:
        raise Failed("%s: the source sets name %s, which is not there" % (directory, ", ".join(missing)))
    return [os.path.join(directory, name) for group in TARGET_SETS for name in SETS[group]]


def empty(out):
    """Makes `out` an empty directory of this tool's: one that does not exist yet, is empty, or
    carries the marker of an earlier run."""
    if os.path.lexists(out):
        if not stat.S_ISDIR(os.lstat(out).st_mode):
            raise Failed("%s is not a directory" % out)
        if os.listdir(out) and not os.path.lexists(os.path.join(out, MARKER)):
            raise Failed("%s holds something this tool did not make; name an empty directory" % out)
        shutil.rmtree(out)
    os.makedirs(out)
    with open(os.path.join(out, MARKER), "w") as f:
        f.write("made by conformance/ProbeKit/Linux/target.py\n")


def command(argv, timeout, what):
    """Runs a compiler or a tool; what it says goes where this tool's output goes."""
    say("$ " + " ".join(argv))
    try:
        status = subprocess.run(argv, stdin=subprocess.DEVNULL, stdout=OUTPUT, timeout=timeout).returncode
    except subprocess.TimeoutExpired:
        raise Failed("%s did not end within %d seconds" % (what, timeout))
    except OSError as error:
        raise Failed("%s could not be run: %s: %s" % (what, argv[0], error.strerror))
    if status != 0:
        raise Failed("%s ended with status %d" % (what, status))


def library(flags, module, sources, out, timeout):
    """Compiles `sources` as the module `module` for the target into `out` and returns `flags` with it added."""
    include, lib = os.path.join(out, "include"), os.path.join(out, "lib")
    for directory in (include, lib):
        os.makedirs(directory)
    interface, made = os.path.join(include, module + ".swiftmodule"), os.path.join(lib, "lib%s.so" % module)
    command([flags["swiftc"], "-target", flags["triple"], "-swift-version", SWIFT_VERSION, "-module-name", module,
             "-parse-as-library", "-Onone", "-whole-module-optimization", "-emit-module", "-emit-module-path", interface,
             "-emit-library", "-module-link-name", module, *flags["swiftc_flags"], *flags["link_flags"],
             "-Xlinker", "-soname", "-Xlinker", "lib%s.so" % module, "-Xlinker", "--no-undefined", *sources, "-o", made],
            timeout, "the build of the module %s for %s" % (module, flags["triple"]))
    for path in (interface, made):
        if not os.path.isfile(path):
            raise Failed("the compiler ended with status 0 and did not write %s" % path)
    return dict(flags, swiftc_flags=flags["swiftc_flags"] + ["-I", include], link_flags=flags["link_flags"] + ["-L", lib, "-Xlinker", "-rpath", "-Xlinker", lib])


def stage(kit, out, own, timeout):
    """Writes the stage of the self-probes `own` below `out` and returns its sources and its token."""
    tree, staged = os.path.join(out, "tree"), os.path.join(out, "stage")
    for directory in (os.path.join(tree, "conformance", "probes"), os.path.join(tree, "conformance", "holdout"), staged):
        os.makedirs(directory)
    sources = [os.path.join(staged, "Stage.swift")]
    shutil.copyfile(os.path.join(kit, "Linux", "Stage", "Stage.swift"), sources[0])
    for name in sorted(own):
        probe = own[name]
        path = os.path.join(tree, *probe.tree_parts())
        os.makedirs(os.path.dirname(path), exist_ok=True)
        for copy in (path, os.path.join(staged, probe.function + ".swift")):
            with open(copy, "wb") as f:
                f.write(probe.source)
        sources.append(os.path.join(staged, probe.function + ".swift"))
    table = os.path.join(staged, "RegisteredProbes.swift")
    command([sys.executable, "-B", os.path.join(REPO, "tools", "gen-registry"), "--root", tree, "--output", table], timeout, "tools/gen-registry")
    try:
        rows = runner.read_regular(table, "the table of the stage")
    except ValueError as error:
        raise Failed(str(error))
    token = runner.stage_token(rows, [own[name] for name in sorted(own)])
    with open(os.path.join(staged, "Staged.swift"), "w") as f:
        f.write(runner.STAGED % token)
    return sources + [table, os.path.join(staged, "Staged.swift")], token


def build(flags_path, out, kit, timeout, host=None):
    """The whole step. `host`, for the tests, stands in for the host the compiler writes."""
    flags = read_flags(flags_path)
    kit_sources = set_sources(kit)
    made = runner.Runner(out, limiter=[], host=host or os.path.join(out, "bin", "ProbeHost"))
    made.self_probes = os.path.join(kit, "Linux", "SelfProbes")
    made.work_parts = ()
    without = sorted(name for name, group in PROBE_SETS.items() if group not in TARGET_SETS)
    try:
        own = made.own_probes(without)
        timezone = runner.Runner(REPO).pin()
    except runner.Stop as stop:
        raise Failed(stop.message)
    empty(out)
    os.makedirs(os.path.join(out, "bin"))
    for name in left_out():
        say("target.py: the source set %s (%s) is not built for %s: it waits for %s" % (name, ", ".join(SETS[name]), flags["triple"], WAITS[name]))
    for name in without:
        say("target.py: the self-probe %s is not run: it needs the source set %s" % (name, PROBE_SETS[name]))
    kit_flags = library(flags, "ProbeKit", kit_sources, out, timeout)
    sources, token = stage(kit, out, own, timeout)
    flags = library(kit_flags, "ProbeStage", sources, os.path.join(out, "stage"), timeout)
    command([flags["swiftc"], "-target", flags["triple"], "-swift-version", SWIFT_VERSION, "-module-name", "ProbeHost", "-Onone",
             *flags["swiftc_flags"], os.path.join(kit, "Linux", "Host", "main.swift"), "-o", os.path.join(out, "bin", "ProbeHost"), *flags["link_flags"]],
            timeout, "the build of the probe host for %s" % flags["triple"])
    with open(os.path.join(out, "bin", "Info.plist"), "wb") as f:
        plistlib.dump({"CFBundleIdentifier": "org.nashi.ProbeHost"}, f)
    try:
        made.self_check(own, token, timezone, without)
    except runner.Stop as stop:
        raise Failed("in the host built for %s: %s" % (flags["triple"], stop.message))
    with open(os.path.join(out, "flags.json.tmp"), "w") as f:
        json.dump(kit_flags, f, indent=1)
        f.write("\n")
    os.rename(os.path.join(out, "flags.json.tmp"), os.path.join(out, "flags.json"))
    say("target.py: OK %s: ProbeKit (%s) and the probe host are built, and %d self-probes ended as written: %s"
        % (flags["triple"], ", ".join(TARGET_SETS), len(own), ", ".join(sorted(own))))


def main():
    parser = argparse.ArgumentParser(prog="target.py", description="Build ProbeKit and the probe host for the Nashi target and run the self-probes.")
    parser.add_argument("--flags", required=True, help="the flags.json of the modules built for the target")
    parser.add_argument("--out", required=True, help="the directory to build into")
    parser.add_argument("--kit", default=os.path.dirname(HERE), help="the directory of ProbeKit (default: the one this tool lies in)")
    parser.add_argument("--timeout", type=int, default=900, help="seconds one compiler command may take")
    args = parser.parse_args()
    if not 1 <= args.timeout <= TIMEOUT_LIMIT:
        parser.error("--timeout must be from 1 to %d" % TIMEOUT_LIMIT)
    try:
        build(os.path.abspath(args.flags), os.path.abspath(args.out), os.path.abspath(args.kit), args.timeout)
    except Failed as error:
        print("target.py: error: %s" % error, file=sys.stderr)
        return FAILED
    except OSError as error:
        print("target.py: error: %s: %s" % (error.filename or "a file", error.strerror), file=sys.stderr)
        return FAILED
    return 0


if __name__ == "__main__":
    sys.exit(main())
