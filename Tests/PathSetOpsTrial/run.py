#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""The trial of docs/spec/CoreGraphics/path-sets-trial.md: builds each candidate outside Sources/,
runs the public PathDerived probes that name a set operation against it, and counts the answers.

Usage, at the root of a worktree after `make build`, with every source tree fetched as the memo says:
  python3 -I Tests/PathSetOpsTrial/run.py --work <new dir> --skia <dir> --clipper <dir>
      --bezierkit <dir> --cargo <cargo> [--verbose]
CARGO_HOME holds the crates that `cargo fetch` got for the two manifests here.
"""
import argparse
import json
import math
import os
import re
import shutil
import subprocess
import sys
import time

sys.dont_write_bytecode = True
ROOT = os.getcwd()
HERE = os.path.join(ROOT, "Tests", "PathSetOpsTrial")
sys.path.insert(0, os.path.join(ROOT, "tools", "comparator"))
import compare  # noqa: E402

PROBES = os.path.join(ROOT, "conformance", "probes", "CoreGraphics", "PathDerived")
GOLDENS = os.path.join(ROOT, "conformance", "goldens", "CoreGraphics", "PathDerived")
MEMBERS = re.compile(r"\.(union|intersection|subtracting|symmetricDifference|normalized|lineIntersection|lineSubtracting)\b")

# Relative to the root of a Skia checkout: what the path operations link against.
SKIA = """
src/pathops/SkAddIntersections src/pathops/SkDConicLineIntersection src/pathops/SkDCubicLineIntersection
src/pathops/SkDCubicToQuads src/pathops/SkDLineIntersection src/pathops/SkDQuadLineIntersection
src/pathops/SkIntersections src/pathops/SkOpAngle src/pathops/SkOpBuilder src/pathops/SkOpCoincidence
src/pathops/SkOpContour src/pathops/SkOpCubicHull src/pathops/SkOpEdgeBuilder src/pathops/SkOpSegment
src/pathops/SkOpSpan src/pathops/SkPathOpsAsWinding src/pathops/SkPathOpsCommon src/pathops/SkPathOpsConic
src/pathops/SkPathOpsCubic src/pathops/SkPathOpsCurve src/pathops/SkPathOpsDebug src/pathops/SkPathOpsLine
src/pathops/SkPathOpsOp src/pathops/SkPathOpsQuad src/pathops/SkPathOpsRect src/pathops/SkPathOpsSimplify
src/pathops/SkPathOpsTSect src/pathops/SkPathOpsTightBounds src/pathops/SkPathOpsTypes
src/pathops/SkPathOpsWinding src/pathops/SkPathWriter src/pathops/SkReduceOrder
src/core/SkIDChangeListener src/core/SkGeometry src/core/SkMatrix src/core/SkPath src/core/SkPathBuilder
src/core/SkRect src/core/SkPathData src/core/SkPathIter src/core/SkPathPriv src/core/SkEdgeClipper
src/core/SkPathRaw src/core/SkPathRawShapes src/core/SkRRect src/core/SkLineClipper
src/base/SkArenaAlloc src/base/SkContainers src/base/SkDebug src/base/SkDeque src/base/SkTDArray
src/base/SkSemaphore src/base/SkBezierCurves src/base/SkCubics src/base/SkMalloc src/base/SkQuads
src/base/SkSafeMath src/base/SkFloatingPoint
src/ports/SkLog_stdio src/ports/SkMemory_malloc
""".split()


def run(command, **options):
    done = subprocess.run(command, **options)
    if done.returncode != 0:
        sys.exit("%s ended with status %d" % (" ".join(command[:3]), done.returncode))
    return done


def cxx_library(work, name, sources, includes):
    """A static library of the sources; answers (path, seconds, bytes of code and data)."""
    directory = os.path.join(work, name)
    os.makedirs(directory)
    start = time.monotonic()
    jobs, objects = [], []
    for source in sources:
        objects.append(os.path.join(directory, os.path.basename(source)[:-4] + ".o"))
        jobs.append(["g++", "-std=c++20", "-O2", "-DNDEBUG", "-fPIC", "-ffunction-sections", "-fdata-sections",
                     "-fno-exceptions" if name == "skia" else "-fexceptions", "-w",
                     *["-I" + i for i in includes], "-c", source, "-o", objects[-1]])
    running = []
    for job in jobs + [None] * 12:
        if len(running) == 12 or job is None and running:
            process = running.pop(0)
            if process.wait() != 0:
                sys.exit("a compilation of %s failed" % name)
        if job:
            running.append(subprocess.Popen(job))
    library = os.path.join(directory, "lib%s.a" % name)
    run(["ar", "rcs", library, *objects])
    return library, time.monotonic() - start


def swift_trial(work, flags, name, files, extra):
    out = os.path.join(work, "trial-" + name)
    start = time.monotonic()
    run([flags["swiftc"], "-target", flags["triple"], "-swift-version", "5", "-O", "-wmo", "-suppress-warnings",
         "-module-name", "Trial", *flags["swiftc_flags"], *files, *flags["link_flags"], "-lProbeKit",
         *extra, "-o", out])
    return out, time.monotonic() - start


def stripped(path):
    copy = path + ".stripped"
    run(["strip", "-s", "-o", copy, path])
    return os.path.getsize(copy)


# Geometry of the judge's side: paths as lists of (verb, points).

def flatten(elements, close):
    lines, current, start = [], None, None
    for verb, points in elements:
        if verb == 0:
            if close and current != start:
                lines.append((current, start))
            current = start = points[0]
        elif verb == 4:
            if current != start:
                lines.append((current, start))
            current = start
        else:
            curve = [current] + points
            steps = 1 if verb == 1 else 96
            for i in range(1, steps + 1):
                t = i / steps
                p = curve
                while len(p) > 1:
                    p = [((1 - t) * a[0] + t * b[0], (1 - t) * a[1] + t * b[1]) for a, b in zip(p, p[1:])]
                lines.append((current, p[0]))
                current = p[0]
    if close and current != start:
        lines.append((current, start))
    return lines


def winding(lines, x, y):
    total = 0
    for (ax, ay), (bx, by) in lines:
        if (ay <= y < by or by <= y < ay) and ax + (y - ay) / (by - ay) * (bx - ax) > x:
            total += 1 if by > ay else -1
    return total


def distance(lines, x, y):
    best = math.inf
    for (ax, ay), (bx, by) in lines:
        dx, dy = bx - ax, by - ay
        square = dx * dx + dy * dy
        u = max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / square)) if square else 0.0
        best = min(best, math.hypot(x - ax - u * dx, y - ay - u * dy))
    return best


def samples(lines, count=53):
    xs = [p[0] for line in lines for p in line]
    ys = [p[1] for line in lines for p in line]
    if not xs:
        return [], 0
    low, high = (min(xs), min(ys)), (max(xs), max(ys))
    size = max(high[0] - low[0], high[1] - low[1], 1e-300)
    low = (low[0] - size * 0.05, low[1] - size * 0.05)
    step = size * 1.1 / count
    # Irrational offsets keep the grid off the edges of axis-parallel and diagonal operands.
    return [(low[0] + (i + 0.4142) * step, low[1] + (j + 0.7321) * step)
            for i in range(count) for j in range(count)], size


def path_of(elements):
    return [(e["verb"], [tuple(p) for p in e["points"]]) for e in elements]


OPERATIONS = [lambda a, b: a or b, lambda a, b: a and b, lambda a, b: a and not b, lambda a, b: a != b,
              lambda a, b: a]


def region_of_call(call):
    """Whether the answer of one area operation fills what the operation on the operands' filled
    regions fills, at sample points away from the operands' edges. None for operands that are not
    finite."""
    try:
        a, b, result = (flatten(path_of(call[k]), True) for k in ("a", "b", "result"))
        points, size = samples(a + b)
    except TypeError:
        return None
    for x, y in points:
        if distance(a + b, x, y) < size * 2e-3:
            continue
        inside = [w & 1 != 0 if call["evenOdd"] else w != 0 for w in (winding(a, x, y), winding(b, x, y))]
        if OPERATIONS[call["op"]](*inside) != (winding(result, x, y) != 0):
            return False
    return True


def same_lines(first, second):
    """Whether two open paths cover the same points."""
    if not first or not second:
        return not first and not second
    size = max(max(abs(c) for line in first for p in line for c in p), 1.0)
    for one, other in ((first, second), (second, first)):
        for (ax, ay), (bx, by) in one:
            for i in range(9):
                if distance(other, ax + (bx - ax) * i / 8, ay + (by - ay) * i / 8) > size * 1e-4:
                    return False
    return True


def near(a, b):
    return abs(a - b) <= 1e-3 * max(1.0, abs(a))


def same_records(golden, actual, lines):
    """Whether what the records say of a region agrees: emptiness, box and containment. An open
    line's elements have no containment to agree on: what Nashi's own contains reads from them is
    not the candidate's answer, and same_elements_region compares what they cover."""
    others = {r["key"]: r["value"] for r in actual["records"]}
    for record in golden["records"]:
        value, other = record["value"], others.get(record["key"])
        if not (isinstance(value, dict) and "box" in value):
            continue
        keys = ("empty", "null") if lines and "elements" in value else ("empty", "null", "winding", "evenOdd")
        if other is None or any(value[k] != other[k] for k in keys if k in value):
            return False
        if not value["null"] and not all(isinstance(x, (int, float)) and isinstance(y, (int, float)) and near(x, y)
                                         for x, y in zip(value["box"], other["box"])):
            return False
    return True


def same_elements_region(golden, actual, lines):
    others = {r["key"]: r["value"] for r in actual["records"]}
    for record in golden["records"]:
        value = record["value"]
        if not (isinstance(value, dict) and "elements" in value):
            continue
        try:
            first, second = (flatten([(e["type"], [tuple(map(float, p)) for p in e["points"]]) for e in v["elements"]],
                                     not lines) for v in (value, others[record["key"]]))
            if lines:
                if not same_lines(first, second):
                    return False
                continue
            points, size = samples(first + second)
        except (TypeError, ValueError):
            continue  # points that are not numbers are judged by the other records alone
        for x, y in points:
            if distance(first, x, y) < size * 2e-3:
                continue
            if (winding(first, x, y) != 0) != (winding(second, x, y) != 0):
                return False
    return True


def without_containment(document):
    """The document without the containment answers of the records that list their elements: the
    elements are the candidate's answer, and Nashi's own contains reads them."""
    for record in document["records"]:
        value = record["value"]
        if isinstance(value, dict) and "elements" in value:
            value.pop("winding", None)
            value.pop("evenOdd", None)
    return document


def judge(executable, name, environment):
    """One of "elements", "region", "other", with the reason."""
    with open(os.path.join(GOLDENS, name + ".json"), encoding="utf-8") as f:
        text = f.read()
    try:
        done = subprocess.run([executable, name], capture_output=True, text=True, timeout=30, env=environment)
    except subprocess.TimeoutExpired:
        return "other", "timed out"
    if done.returncode != 0:
        return "other", {3: "no such operation", 4: "the operation failed"}.get(done.returncode, "crashed (%d)" % done.returncode)
    differences = compare.compare_documents(compare.loads(text), compare.loads(done.stdout))
    if not differences:
        return "elements", ""
    if not compare.compare_documents(without_containment(compare.loads(text)),
                                     without_containment(compare.loads(done.stdout))):
        return "elements", "only Nashi's contains differs: " + differences[0][:120]
    golden, actual = json.loads(text), json.loads(done.stdout)
    calls = [json.loads(line[5:]) for line in done.stderr.splitlines() if line.startswith("CALL ")]
    lines = any(c["op"] >= 5 for c in calls)
    good = same_records(golden, actual, lines) and same_elements_region(golden, actual, lines)
    if good and not lines:
        good = all(region_of_call(c) is not False for c in calls)
    return ("region" if good else "other"), differences[0][:160]


def family(name):
    if name.startswith("clip_"):
        return name.split("_")[1]
    if name.startswith("set_"):
        return name.split("_")[1]
    if name.startswith("normalize_"):
        return "normalized"
    return "union"  # independence_union


def main():
    parser = argparse.ArgumentParser()
    for option in ("--work", "--skia", "--clipper", "--bezierkit", "--cargo"):
        parser.add_argument(option, required=True)
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()
    work = os.path.abspath(args.work)
    os.makedirs(work)
    with open(os.path.join(ROOT, ".build", "nashi-target", "ProbeKit", "flags.json")) as f:
        flags = json.load(f)

    names = []
    for entry in sorted(os.listdir(PROBES)):
        if entry.endswith(".swift"):
            with open(os.path.join(PROBES, entry), encoding="utf-8") as f:
                if MEMBERS.search(f.read()):
                    names.append(entry[:-6])
    compiles = [n for n in names if n.startswith("compile_")]
    probes = [n for n in names if n not in compiles]
    main_swift = os.path.join(work, "main.swift")
    with open(main_swift, "w") as f:
        f.write("import ProbeKit\nimport Foundation\n")
        f.write("let name = CommandLine.arguments[1]\n")
        f.write('let recorder = Recorder(probeID: "CoreGraphics/PathDerived/" + name)\nswitch name {\n')
        for n in names:
            f.write('case "%s": probe_CoreGraphics_PathDerived_%s(recorder)\n' % (n, n))
        f.write("default: exit(2)\n}\nprint(recorder.resultJSON())\n")
    common = [main_swift, os.path.join(HERE, "Bridge.swift")] + [os.path.join(PROBES, n + ".swift") for n in names]
    c_bridge = [os.path.join(HERE, "CBackend.swift"), "-import-objc-header", os.path.join(HERE, "trial.h")]

    built = {}
    collect = ["-Xlinker", "--gc-sections"]
    skia, skia_time = cxx_library(work, "skia", [os.path.join(args.skia, s + ".cpp") for s in SKIA], [args.skia])
    clipper_root = os.path.join(args.clipper, "CPP", "Clipper2Lib")
    clipper, clipper_time = cxx_library(work, "clipper", [os.path.join(clipper_root, "src", "clipper.engine.cpp")],
                                        [os.path.join(clipper_root, "include")])
    for name, library, seconds, includes in (("skia", skia, skia_time, [args.skia]),
                                             ("clipper", clipper, clipper_time, [os.path.join(clipper_root, "include")])):
        adapter = os.path.join(HERE, "%sBackend.cpp" % name.capitalize())
        glue, _ = cxx_library(work, name + "-adapter", [adapter], includes + [HERE])
        built[name] = (swift_trial(work, flags, name, common + c_bridge,
                                   ["-Xlinker", glue, "-Xlinker", library, "-lstdc++", *collect])[0], seconds)

    module = os.path.join(work, "bezierkit")
    os.makedirs(module)
    library_directory = os.path.join(args.bezierkit, "BezierKit", "Library")
    sources = sorted(os.path.join(library_directory, n) for n in os.listdir(library_directory)
                     if n.endswith(".swift") and "ObjC" not in n and n != "Draw.swift")
    start = time.monotonic()
    run([flags["swiftc"], "-target", flags["triple"], "-swift-version", "5", "-O", "-wmo", "-suppress-warnings",
         "-module-name", "BezierKit", "-parse-as-library", "-emit-module", "-emit-module-path",
         os.path.join(module, "BezierKit.swiftmodule"), "-emit-library", "-static", *flags["swiftc_flags"], *sources,
         "-o", os.path.join(module, "libBezierKit.a"), os.path.join(HERE, "BezierKitMath.swift")])
    seconds = time.monotonic() - start
    built["bezierkit"] = (swift_trial(work, flags, "bezierkit", common + [os.path.join(HERE, "BezierKitBackend.swift")],
                                      ["-I", module, "-Xlinker", os.path.join(module, "libBezierKit.a"), *collect])[0], seconds)
    executable, seconds = swift_trial(work, flags, "own", common + [os.path.join(HERE, "OwnBackend.swift")], collect)
    start = time.monotonic()
    run([flags["swiftc"], "-target", flags["triple"], "-swift-version", "5", "-O", "-wmo", "-suppress-warnings",
         "-module-name", "Own", "-parse-as-library", "-emit-library", "-static", *flags["swiftc_flags"],
         os.path.join(HERE, "Bridge.swift"), os.path.join(HERE, "OwnBackend.swift"),
         "-o", os.path.join(work, "libOwn.a")])
    built["own"] = (executable, time.monotonic() - start)
    stub = os.path.join(work, "Stub.swift")
    with open(stub, "w") as f:
        f.write("import Foundation\nfunc backend(_ op: Op, _ a: [Element], _ b: [Element], _ evenOdd: Bool) "
                "-> [Element] { exit(3) }\n")
    baseline = stripped(swift_trial(work, flags, "none", common + [stub], collect)[0])
    for name in ("linesweeper", "flo_curves"):
        target = os.path.join(work, name)
        start = time.monotonic()
        run([args.cargo, "build", "--release", "--offline", "--quiet", "--target-dir", target,
             "--manifest-path", os.path.join(shutil.copytree(os.path.join(HERE, name), target + "-source"), "Cargo.toml")],
            env=dict(os.environ, PATH=os.path.dirname(os.path.abspath(args.cargo)) + os.pathsep + os.environ["PATH"]))
        seconds = time.monotonic() - start
        library = os.path.join(target, "release", "libtrial_%s.a" % name)
        built[name] = (swift_trial(work, flags, name, common + c_bridge,
                                   ["-Xlinker", library, "-lpthread", "-ldl", "-lm", *collect])[0], seconds)

    for name, (executable, seconds) in built.items():
        print("== %s: library build %.1f s, %d bytes over the stripped executable without a backend"
              % (name, seconds, stripped(executable) - baseline))
        for convention, environment in (("as the adapter gives them", dict(os.environ)),
                                        ("closed contours reversed", dict(os.environ, TRIAL_REVERSE="1"))):
            results = {probe: judge(executable, probe, environment) for probe in probes}
            table = {}
            for probe, (kind, _) in results.items():
                table.setdefault(family(probe), {"elements": 0, "region": 0, "other": 0})[kind] += 1
            total = {k: sum(row[k] for row in table.values()) for k in ("elements", "region", "other")}
            print(" %s:" % convention)
            for key in sorted(table):
                print("  %-20s %s" % (key, table[key]))
            print("  %-20s %s" % ("total of %d" % len(probes), total))
            for reason in ("no such operation", "the operation failed", "crashed", "timed out", "only Nashi"):
                count = sum(1 for _, why in results.values() if why.startswith(reason))
                if count:
                    print("  %s: %d" % (reason, count))
            if args.verbose:
                for probe, (kind, why) in results.items():
                    if why and why != "no such operation":
                        print("   ", probe, kind, why)
    print("compile probes that name the members, not counted above: %d" % len(compiles))


if __name__ == "__main__":
    main()
