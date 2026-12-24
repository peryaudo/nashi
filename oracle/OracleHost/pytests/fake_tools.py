# SPDX-License-Identifier: Apache-2.0
"""Stand-ins for the tools of the Mac that oracle/run.sh calls, for test_run.py.

    python3 fake_tools.py <xcrun|xcodebuild|sw_vers|codesign> <arguments...>

The machine they pretend to be is $FAKE_ORACLE/machine.json, written by the test; every call is
appended to $FAKE_ORACLE/calls.jsonl. The simulated host app follows oracle/OracleHost/README.md
("Plan", "Journal", "Output") and knows nothing of run.py.
"""
import json
import os
import plistlib
import shutil
import sys

STATE = os.environ["FAKE_ORACLE"]


def load(name, default):
    try:
        with open(os.path.join(STATE, name)) as f:
            return json.load(f)
    except FileNotFoundError:
        return default


def save(name, value):
    with open(os.path.join(STATE, name), "w") as f:
        json.dump(value, f)


def fail(message, status=1):
    sys.stderr.write(message + "\n")
    sys.exit(status)


def option(args, name):
    return args[args.index(name) + 1] if name in args else None


def compile_swift(machine, args):
    module = option(args, "-module-name")
    output = option(args, "-o")
    sources = [a for a in args if a.endswith(".swift")]
    if module == "ProbeKit":
        if machine.get("probekit_error"):
            fail("%s:1:1: error: %s" % (sources[0], machine["probekit_error"]))
        for path in (output, option(args, "-emit-module-path")):
            with open(path, "w") as f:
                f.write("ProbeKit")
        return
    include = option(args, "-I")
    if include is None:
        fail("<unknown>:0: error: no such module 'ProbeKit'")
    archive = os.path.join(include, "libProbeKit.a")
    force_load = ["-Xlinker", "-force_load", "-Xlinker", archive]
    if module != "OracleHost" or not os.path.exists(os.path.join(include, "ProbeKit.swiftmodule")) \
            or not os.path.exists(archive) or not any(args[i:i + len(force_load)] == force_load for i in range(len(args))):
        fail("<unknown>:0: error: no such module 'ProbeKit'")
    table = [s for s in sources if os.path.basename(s) == "RegisteredProbes.swift"]
    entry = [s for s in sources if os.path.basename(s) == "main.swift"]
    core = [s for s in sources if os.path.basename(s) == "HostRun.swift"]
    if len(table) != 1 or len(entry) != 1 or len(core) != 1:
        fail("<unknown>:0: error: the host's sources are not all there")
    with open(table[0]) as f:
        rows = f.read().splitlines()
    built = []
    errors = []
    failing = []  # the errors, by probe
    for path in sources:
        for tree in ("/stage/conformance/probes/", "/stage/conformance/holdout/"):
            if tree in path:
                identifier = path.rpartition(tree)[2][:-len(".swift")]
                built.append(identifier)
                row = [n for n, line in enumerate(rows, 1) if '"%s"' % identifier in line]
                if len(row) != 1:
                    fail("%s:1:1: error: the table has no single row for %s" % (table[0], identifier))
                first = len(errors)
                if identifier in machine.get("build_errors", {}):
                    errors.append("%s:3:9: error: %s\n    let x = y\n        ^\n%s:1:1: note: declared here"
                                  % (path, machine["build_errors"][identifier], entry[0]))
                if identifier in machine.get("notes_into", {}):  # an error in this probe with a note placed in another
                    other = [s for s in sources if s.endswith("/%s.swift" % machine["notes_into"][identifier][0])]
                    if other:
                        errors.append("%s:4:6: error: invalid redeclaration of 'helper()'\n%s:2:6: note: 'helper()' previously declared here\n%s\n     ^"
                                      % (path, other[0], machine["notes_into"][identifier][1]))
                if identifier in machine.get("table_errors", {}):
                    errors.append("%s:%d:80: error: %s" % (table[0], row[0], machine["table_errors"][identifier]))
                if identifier in machine.get("compiler_dies_on", {}):  # an error the probe causes that has no place in it
                    errors.append(machine["compiler_dies_on"][identifier].replace("@OUTPUT@", output).replace("@SOURCE@", path))
                if len(errors) > first:
                    failing.append(errors[first:])
                if identifier in machine.get("warnings", {}):
                    sys.stderr.write("%s:2:1: warning: %s\n" % (path, machine["warnings"][identifier]))
    if machine.get("names_one_probe") and failing:  # a compiler that stops at the first source that fails
        errors = failing[0]
    if set(machine.get("dies_together", [])) and set(machine["dies_together"]) <= set(built):  # probes that only fail in one build
        errors = ["error: compile command failed due to signal 11"]
    if machine.get("bare_error") and not built:  # a host that builds with a probe and not by itself
        errors.append(machine["bare_error"])
    if machine.get("host_error"):
        errors.append("%s:5:1: error: %s" % (entry[0], machine["host_error"]))
    if machine.get("unplaced_error"):
        errors.append(machine["unplaced_error"])
    if errors:
        fail("\n".join(errors))
    with open(output, "w") as f:
        json.dump(sorted(built), f)


def document(identifier, digest, value, keys):
    return json.dumps({"probe": identifier, "schema": 1, "source_sha256": digest, "screenshots": keys,
                       "records": [{"key": "v", "kind": "value", "value": value}]}, indent=2, sort_keys=True) + "\n"


def cases_document(machine, identifier, digest, behavior, timeout):
    """What a probe that reads its input records (README.md, "Input"): the header, then one
    record for each case, after the marker line of the case. `cases` of the probe's behavior says
    by case id what a case does: `crash` or `timeout` (always), `crash_on` (the numbers of the
    times the case is run on which it ends the host), `values` (what it records, by the time it
    is run; otherwise the number of its operations)."""
    path = os.environ.get("SIMCTL_CHILD_NASHI_PROBE_INPUT")
    if path is None:
        sys.stderr.write("Fatal error: NashiFuzz: unusable input: NASHI_PROBE_INPUT is not set\n")
        sys.exit(134)
    with open(path) as f:
        batch = json.load(f)
    with open(os.path.join(STATE, "inputs.jsonl"), "a") as f:
        f.write(json.dumps({"path": path, "ids": [case["id"] for case in batch["cases"]], "module": batch.get("module")}) + "\n")
    counts = load("case-counts.json", {})
    records = [{"key": "fuzz", "kind": "value", "value": {"cases": len(batch["cases"]), "format": 1}}]
    for case in batch["cases"]:
        sys.stderr.write("NashiFuzz: case %s\n" % case["id"])
        how = behavior["cases"].get(case["id"], {})
        attempt = counts.get(case["id"], 0) + 1
        counts[case["id"]] = attempt
        save("case-counts.json", counts)
        if how.get("crash") or attempt in how.get("crash_on", []):
            sys.stderr.write("Fatal error: boom in the case %s\n" % case["id"])
            sys.exit(134)
        if how.get("timeout"):
            timeout()
        values = how.get("values", [len(case.get("ops", []))])
        records.append({"key": "case " + case["id"], "kind": "value", "value": values[min(attempt, len(values)) - 1]})
    return json.dumps({"probe": identifier, "schema": 1, "source_sha256": digest, "screenshots": [], "records": records}, indent=2, sort_keys=True) + "\n"


def host(machine, args):
    """The host app, as README.md describes it."""
    directory = os.path.join(STATE, "container", "Documents", "oracle")
    mode = machine.get("host", "")
    if mode == "silent":
        return
    if mode == "dies_silent":  # a host that ends with a failure before it wrote anything
        fail("Fatal error: the host died before its journal", 134)
    with open(os.path.join(directory, "plan.json")) as f:
        plan = json.load(f)
    with open(os.path.join(STATE, "plans.jsonl"), "a") as f:  # for the test: the run keeps no plan in the container
        f.write(json.dumps(plan) + "\n")
    if plan.get("plan") != 1 or not plan.get("probes") or not 0 < plan["timeout_seconds"] <= 600:
        fail("OracleHost: the plan is refused", 64)
    out = os.path.join(directory, "out")
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)
    journal = open(os.path.join(out, "journal.txt"), "w")

    def line(text, newline="\n", echo=True):
        journal.write(text + newline)
        journal.flush()
        if echo:
            sys.stderr.write("OracleHost: %s\n" % text)

    line("begin " + (plan["run"] if mode != "other_token" else "r0-l0-stale"))
    if machine.get("host_blocks_shots"):  # not the host's doing: something takes a name the run needs while the host runs
        with open(machine["host_blocks_shots"], "w") as f:
            f.write("in the way")
    if machine.get("host_makes_directory"):  # the same, with a directory
        os.makedirs(machine["host_makes_directory"], exist_ok=True)
    if machine.get("host_makes_link") and not os.path.lexists(machine["host_makes_link"][1]):  # and with a link that leads elsewhere
        os.symlink(*machine["host_makes_link"])
    locale = machine.get("host_locale", option(args, "-AppleLocale") or "en_US")
    zone = machine.get("host_timezone", os.environ.get("SIMCTL_CHILD_TZ") or "America/Los_Angeles")
    line("env " + json.dumps({"locale": locale, "locale_expected": plan["locale"], "timezone": zone, "timezone_expected": plan["timezone"]}))
    if locale != plan["locale"] or zone != plan["timezone"]:
        line("stop environment")
        return
    if mode == "no_progress":
        return
    with open(os.path.join(STATE, "installed", "OracleHost")) as f:
        built = json.load(f)
    counts = load("counts.json", {})
    for entry in plan["probes"]:
        identifier = entry["id"]
        behavior = machine.get("probes", {}).get(identifier, {})
        if identifier not in built or behavior.get("missing"):
            line("missing " + identifier)
            continue
        attempt = counts.get(identifier, 0) + 1
        counts[identifier] = attempt
        save("counts.json", counts)
        if behavior.get("out_of_order"):
            line("start Other/Probe/name")
            return
        line("start " + identifier, echo=not behavior.get("start_not_printed"))  # a console that lost the line
        for text in behavior.get("says", []):  # what the probe prints
            sys.stderr.write(text + "\n")
        if attempt in behavior.get("crash_on", []):
            sys.stderr.write("Fatal error: ProbeKit: %s\n" % behavior.get("crash_message", "boom in %s" % identifier))
            sys.exit(134)
        if attempt in behavior.get("timeout_on", []):
            line("timeout " + identifier)
            sys.exit(70)
        values = behavior.get("values", [1])
        if behavior.get("leaves_keychain_item"):  # records how many items it found, then adds one
            items = load("keychain.json", [])
            values = [len(items)] * attempt
            save("keychain.json", items + [identifier])
        keys = behavior.get("screenshots", [])
        text = document(identifier, entry["source_sha256"], values[min(attempt, len(values)) - 1], keys)
        if "cases" in behavior:
            def timeout():
                line("timeout " + identifier)
                sys.exit(70)
            text = cases_document(machine, identifier, entry["source_sha256"], behavior, timeout)
        if "raw" in behavior:
            text = behavior["raw"]
        if "replace" in behavior:
            text = text.replace(behavior["replace"][0], behavior["replace"][1])
        path = os.path.join(out, "results", identifier + ".json")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        if behavior.get("result_is_link"):
            os.symlink("/dev/null", path)
        elif not behavior.get("no_result"):
            with open(path, "w") as f:
                f.write(text)
        for key in keys:
            if key in behavior.get("screenshots_unwritten", []):
                continue
            shot = os.path.join(out, "shots", identifier, key + ".png")
            os.makedirs(os.path.dirname(shot), exist_ok=True)
            with open(shot, "wb") as f:
                f.write(b"\x89PNG\r\n\x1a\n" + ("%s run %d" % (key, attempt)).encode())
        if attempt in behavior.get("unfinished_done_on", []):
            line("done " + identifier, newline="")
            sys.exit(137)
        line("done " + identifier)
        if behavior.get("garbage_after"):
            line("resume " + identifier)
        if attempt in behavior.get("die_after_on", []):
            sys.exit(137)
    line("end")
    if machine.get("host") == "line_after_end":
        line("start " + plan["probes"][0]["id"])


def refuse_launch(machine, number):
    """A simctl that ends with a failure and starts no host: the plan it was given is recorded
    for the test, and nothing of it runs. With `refusal_leaves_output` the container then holds
    a document of another value for every probe, and with `refusal_leaves_journal` an entry
    where the journal belongs, which only a host that started leaves: `other_token` (a whole
    journal of another launch), `not_utf8`, `empty`, `directory`, or `link` (to no file)."""
    directory = os.path.join(STATE, "container", "Documents", "oracle")
    with open(os.path.join(directory, "plan.json")) as f:
        plan = json.load(f)
    with open(os.path.join(STATE, "refused-plans.jsonl"), "a") as f:
        f.write(json.dumps(plan) + "\n")
    out = os.path.join(directory, "out")
    if machine.get("refusal_leaves_output"):
        for entry in plan["probes"]:
            path = os.path.join(out, "results", entry["id"] + ".json")
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "w") as f:
                f.write(document(entry["id"], entry["source_sha256"], "of no launch", []))
    kind = machine.get("refusal_leaves_journal")
    if kind:
        os.makedirs(out, exist_ok=True)
        journal = os.path.join(out, "journal.txt")
        lines = ["begin r0-l0-stale", "env " + json.dumps({"locale": plan["locale"], "locale_expected": plan["locale"],
                                                             "timezone": plan["timezone"], "timezone_expected": plan["timezone"]})]
        for entry in plan["probes"]:
            lines += ["start " + entry["id"], "done " + entry["id"]]
        if kind == "directory":
            os.mkdir(journal)
        elif kind == "link":
            os.symlink(os.path.join(out, "absent"), journal)
        else:
            with open(journal, "wb") as f:
                f.write({"other_token": ("\n".join(lines + ["end"]) + "\n").encode(),
                         "not_utf8": b"begin " + plan["run"].encode() + b"\n\xff\n", "empty": b""}[kind])
    path = machine.get("refusal_path", "/devices/%s/data/tmp/launch_console-%d-1" % (machine.get("refusal_names", "FAKE"), number))
    fail("An error was encountered processing the command (domain=NSPOSIXErrorDomain, code=17):\n"
         "Unable to establish FIFO at %s: Error 17\n"
         "File exists" % path, machine.get("refusal_status", 17))


def simctl(machine, args):
    devices = machine["devices"]
    everything = [d for entries in devices.values() for d in entries]

    def device(udid):
        found = [d for d in everything if d["udid"] == udid]
        if len(found) != 1:
            fail("Invalid device: %s" % udid, 164)
        return found[0]

    command = args[0]
    if machine.get("simctl_fails") == command:
        fail("simctl %s: the simulator refused" % command, 1)
    if command == "list":
        if args[2:] != ["-j"] or args[1] not in ("runtimes", "devicetypes", "devices"):
            fail("usage", 2)
        if machine.get("list_garbage") == args[1]:
            print("not json")
            return
        print(json.dumps({args[1]: machine[args[1]]}))
    elif command == "create":
        name, kind, runtime = args[1:]
        if kind not in [t["identifier"] for t in machine["devicetypes"]] or runtime not in [r["identifier"] for r in machine["runtimes"]]:
            fail("Invalid device type or runtime", 1)
        udid = "FAKE-0000-%04d" % (len(everything) + 1)
        devices.setdefault(runtime, []).append({"udid": udid, "name": name, "state": "Shutdown", "isAvailable": True, "deviceTypeIdentifier": kind})
        save("machine.json", machine)
        print(udid)
    elif command == "bootstatus":
        if args[2:] != ["-b"]:
            fail("usage", 2)
        device(args[1])["state"] = "Booted"
        save("machine.json", machine)
    elif command == "keychain":
        if args[2:] != ["reset"] or device(args[1])["state"] != "Booted":
            fail("keychain refused", 1)
        save("keychain.json", [])
    elif command == "terminate":
        device(args[1])
    elif command == "install":
        if device(args[1])["state"] != "Booted":
            fail("Unable to install: the device is not booted", 149)
        app = args[2]
        with open(os.path.join(app, "Info.plist"), "rb") as f:
            info = plistlib.load(f)
        if not os.path.isfile(os.path.join(app, info["CFBundleExecutable"])):
            fail("the bundle has no executable", 1)
        shutil.rmtree(os.path.join(STATE, "installed"), ignore_errors=True)
        shutil.copytree(app, os.path.join(STATE, "installed"))
        os.makedirs(os.path.join(STATE, "container"), exist_ok=True)
    elif command == "get_app_container":
        device(args[1])
        with open(os.path.join(STATE, "installed", "Info.plist"), "rb") as f:
            info = plistlib.load(f)
        if args[2] != info["CFBundleIdentifier"] or args[3] != "data":
            fail("No such bundle", 2)
        print(machine.get("container_answer", os.path.join(STATE, "container")))
    elif command == "launch":
        if args[1:3] != ["--console", "--terminate-running-process"] or device(args[3])["state"] != "Booted":
            fail("launch refused", 1)
        with open(os.path.join(STATE, "installed", "Info.plist"), "rb") as f:
            if args[4] != plistlib.load(f)["CFBundleIdentifier"]:
                fail("No such bundle", 2)
        number = load("launch-calls.json", 0) + 1
        save("launch-calls.json", number)
        refused = machine.get("launch_refused_on", [])
        stale = machine.get("refusal_path")
        # Of a row of leftover FIFOs a launch meets the first that is still there.
        for path in machine.get("refusal_row", []):
            if os.path.lexists(path):
                stale = machine["refusal_path"] = path
                break
        if refused == "always" or number in refused or (stale and os.path.lexists(stale)):
            refuse_launch(machine, number)
        host(machine, args[5:])
    else:
        fail("unknown simctl command %s" % command, 2)


def main():
    name, args = sys.argv[1], sys.argv[2:]
    with open(os.path.join(STATE, "calls.jsonl"), "a") as f:
        f.write(json.dumps({"tool": name, "args": args, "tz": os.environ.get("SIMCTL_CHILD_TZ"),
                            "input": os.environ.get("SIMCTL_CHILD_NASHI_PROBE_INPUT")}) + "\n")
    machine = load("machine.json", None)
    if name in machine.get("absent_tools", []):
        sys.exit(127)
    if name == "xcodebuild" and args == ["-version"]:
        print(machine["xcodebuild"])
    elif name == "sw_vers" and args == ["-productVersion"]:
        print(machine["macos_version"])
    elif name == "sw_vers" and args == ["-buildVersion"]:
        print(machine["macos_build"])
    elif name == "codesign":
        if machine.get("codesign_fails") or args[:4] != ["--force", "--sign", "-", "--timestamp=none"] or not os.path.isdir(args[4]):
            fail("codesign: failed", 1)
    elif name == "xcrun" and args[:1] == ["-f"]:
        sys.exit(1)
    elif name == "xcrun" and args == ["swiftc", "--version"]:
        print(machine["swift"])
    elif name == "xcrun" and args[:3] == ["--sdk", "iphonesimulator", "swiftc"]:
        compile_swift(machine, args[3:])
    elif name == "xcrun" and args[:1] == ["simctl"]:
        simctl(machine, args[1:])
    else:
        fail("%s: unexpected arguments %r" % (name, args), 2)


if __name__ == "__main__":
    main()
