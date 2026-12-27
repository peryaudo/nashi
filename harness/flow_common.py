# SPDX-License-Identifier: Apache-2.0
"""Shared flow decisions and helpers for the review findings check."""
import json
import re

# Budget for each task before harness instructions are added (agent-step.md v1).
TASK_LIMIT_BYTES = 64 * 1024

# Git markers shared by the agent-step.md runner and driver.
RESUMABLE_GIT_OPERATIONS = {
    "rebase-merge": "rebase", "rebase-apply": "rebase", "MERGE_HEAD": "merge",
    "CHERRY_PICK_HEAD": "cherry-pick", "REVERT_HEAD": "revert",
    "sequencer": "sequenced cherry-pick or revert",
}

QUARANTINED = 'A probe listed in conformance/quarantine.txt, or for the holdout in conformance/goldens/_holdout/quarantine.txt, is never edited in place: the oracle refuses a golden for an id either list holds. Discard it with `tools/conform --discard <Module>/<Area>/<name>`, commit what the tool changed, and give up what it asked or ask it under a new name (ADR-0059, ADR-0075). For an unquarantined probe that crashed or timed out, repair it in place or discard it with the same command. Discard only if the last cached answer for the current source was a crash or timeout, no request for the probe or its area is outstanding, and neither set has ever held a golden or a passing line for the id, including in the history of the branch and main (ADR-0108, ADR-0109). Repair in place a probe that did not build.'


QUARANTINED += "\nIf a cache failure blocks a discard, include the full diagnostic from tools/conform in unmet."

UNMET = ("In unmet, state what you could not do of the work this step was given, and why later phases "
         "cannot go on from it. What a later phase supplies is never unmet.")
AUTHOR_GOAL = UNMET + " In open, list any points of the item's goal that a later phase still has to make true or verify."
INITIAL_AUTHOR_GOAL = AUTHOR_GOAL + " The oracle has not run. Missing goldens and unverified probes belong in open."
LANDING_JUDGES = ("What you cannot check yourself, such as the pass rates of an area, is judged by the landing "
                  "and does not belong in `unmet`.")
IMPLEMENTER_GOAL = (UNMET + " In open, list any points of the item's goal that only the landing's judges can verify. "
                    + LANDING_JUDGES)
UNMET_REVIEW_GUIDANCE = ("Report each remaining unmet point on its own line. "
                         "Reuse the exact line for a point a reviewer already judged.")

# The build of an item's start where its first Work step is the implementer's: of that step's kind
# (harness/build-kinds.md). Where only a full build can be made, tools/build makes that.
WORK_BUILD = "NASHI_BUILD_KIND=work make build"


def unmet_lines(unmet):
    return [line.strip() for line in unmet.splitlines() if line.strip()]


def unmet_note_path(path):
    return isinstance(path, str) and re.fullmatch(
        r"DECISIONS\.md|docs/(?:known-gaps|spec)/[\w-]+/[\w.-]+\.md", path, re.ASCII)


def committed_unmet_note(git, path, point):
    """Check the committed regular file, including when landing just rebased it."""
    entry = git("ls-tree", "HEAD", "--", path).stdout
    if entry.partition(" ")[0] not in ("100644", "100755"):
        return False
    return git("grep", "-q", "-I", "-F", "-e", point, "HEAD", "--", path, exits=(0, 1)).returncode == 0

# What can change a verdict besides the judged code (harness/item-result.md, earlier verdicts).
# The judge's directories are taken whole: a list of single tools would miss one.
JUDGING_PATHS = ("Makefile", "Package.swift", "PROMPT.md", ".claude", "tools", "harness", "conformance/ProbeKit",
                 "conformance/SMOKE.txt", "conformance/TARGET_AREAS.txt", "conformance/OPTIONAL_LIBRARIES.txt", "conformance/VARYING.txt",
                 "conformance/quarantine.txt")


def earlier_verdict(given, tip, main, judges):
    """The words before an earlier run's failure. `judges` is None when the files could not be compared."""
    if not given:
        return ("The failure below is from an earlier run, not from this one. Its record does not say for which "
                "tip, main or time it was given: it is a hint to be checked and no open finding.")
    text = ("The failure below is from an earlier run, not from this one. It was given for branch tip "
            f"{given['tip']} on main {given['main']} at {given['time']}.")
    changes = []
    if tip != given["tip"]:
        changes.append(f"the branch has changed (its tip is now {tip})")
    if main != given["main"]:
        changes.append(f"main has changed (it is now {main})")
    if judges is None:
        changes.append("the judging files could not be compared")
    elif judges:
        changes.append("the judging files have changed")
    if not changes:
        return text + " The branch, main and the judging files are unchanged since."
    return text + f" Since then {', '.join(changes)}: it is a hint to be checked and no open finding."
PUBLIC_PROBE_GOAL = ("Make every public probe of the area pass except those the item goal names as left failing "
                     "or the four known-gap cases or the two ways of PROMPT.md §7.6 below cover. "
                     "Name the probes left failing in your summary and in `docs/known-gaps/<Module>/<Area>.md` for the area. "
                     "Use `unmet` only for work the goal requires that you could not do.")


PRIVATE_SCENARIO_GUIDANCE = (
    "Write each scenario of the goal (`--scenario <name>`) as apps/<app>/private/scenarios/<name>/scenario.json "
    "with its fixtures/ (oracle/README.md, \"App scenario\"). After your step the flow has the oracle record each "
    "one that changed, into recorded-trees.json beside it, so put what waits for that in open, not unmet. Nothing "
    "of a private app goes into git. Make no oracle request and never edit a recording.")
OBSERVATION_GUIDANCE = ("Return a rule the goldens do not establish, an input no probe covers, or a value a golden leaves out "
                       "in `probeFindings`. Specify the member, the inputs, and what the probe should record. "
                       "Use `unmet` only for work that neither a probe nor a later phase of the run can supply.")


KNOWN_GAP_CASES = ("A public probe can stay failing in four cases. "
                   "(1) Its subject is a type from a module the target lacks. "
                   "(2) Its setup needs a module the target lacks and has no substitute in a module the target has. "
                   "(3) It names a type from another area that the target does not declare yet. "
                   "(4) It records Swift's reflected name of a class whose Objective-C name differs. "
                   "Leave the probe unskipped and unedited. Leave any missing member undeclared or as `nashiUnimplemented`, without a stand-in. "
                   "Name the probe and what it waits for in `docs/known-gaps/<Module>/<Area>.md` for the area. "
                   "Never leave a probe listed in `conformance/PASSING.txt` failing under this rule.")
KNOWN_GAP_IMPLEMENTER = ("Report the known gap in your summary and continue the run. "
                         "Omit it from `unmet` and `probeFindings`. "
                         "Report a missing setup module in `probeFindings` when a substitute is available "
                         "so the probe author can use it.")
NO_RULE_WAY = ("PROMPT.md §7.6, \"When no rule explains the recordings\": once the probe set is closed, an input "
               "whose recorded values follow no rule the item can find does not keep it open. The probe set is "
               "closed from the start for a `fix` or `app` item, except for the probes its goal names or counts, "
               "and for every item once its second review round begins. The target computes an input of ordinary "
               "use by the best rule found from all the recordings, and a rare one traps with its name. Either way "
               "the probe stays failing and is named in `docs/known-gaps/<Module>/<Area>.md` for the area with what "
               "the oracle records, what the target gives and which recording could settle it. It is no unmet point "
               "of the goal. No value is fitted to a single input, and PROMPT.md §2.3 holds. Never leave a probe "
               "listed in `conformance/PASSING.txt` failing under this rule.")
SINGLE_PIXEL_WAY = ("PROMPT.md §7.6, \"Single pixels in a line of an app\": in an item under a heading of `BACKLOG.md` "
                    "with the words \"First app first\", what is laid out, sized, stored, called back or read through "
                    "accessibility matches the recordings, and so does the color of an area of one color. How single "
                    "pixels come out where an image is filtered, an edge is antialiased, or colors run or blur into each "
                    "other (gradients, shadows, blurs, materials) gets at most one round of recordings to find the rule. "
                    "After it the target draws by the best general rule or the nearest filter Nashi has, and a probe "
                    "that differs only there stays failing with its golden, is named in "
                    "`docs/known-gaps/<Module>/<Area>.md` for the area with its largest difference, and is no unmet "
                    "point of the goal. No table of values measured by the oracle goes under `Sources/` for it. Never "
                    "leave a probe listed in `conformance/PASSING.txt` failing under this rule, or one that passes on "
                    "`main`.")
TWO_WAYS_IMPLEMENTER = ("When a probe fails only for one of these two reasons, name it in the gaps file and your summary, "
                        "return no `unmet` for it, and ask for no further recording of it in `probeFindings`.")


class HoldoutAnswer:
    instruction = "The answer named a holdout probe. Say the same by area only."

    def __init__(self, stop_reason):
        self.stop_reason = stop_reason


class WithheldFinding(str):
    """The public sentence plus a private identity for checking whether a finding repeated."""

    @classmethod
    def from_text(cls, sentence, original):
        finding = cls(sentence)
        finding.identity = digest(original)
        return finding


class HoldoutOpenPoints(HoldoutAnswer):
    stop_reason = "an open goal point names a holdout probe"

    def __init__(self, indexes):
        self.indexes = indexes


def open_point_error(steps, directory, answer):
    if isinstance(answer, dict):
        indexes = [i for i, point in enumerate(answer.get("open", []))
                   if steps.names_holdout(directory, point)]
        if indexes:
            return HoldoutOpenPoints(indexes)


def open_points(role, answer):
    return [f"{role}:\n{point}" for point in answer.get("open", [])]


WORK = {
    'type': 'object',
    'properties': {
        'unmet': { 'type': 'string', 'description': UNMET + ' Use an empty string when there is no such limitation.' },
        'open': { 'type': 'array', 'items': { 'type': 'string' }, 'description': 'Points of the item goal that a later phase still has to make true or verify. Implementers list what only the landing judges can verify. Empty when none.' },
        'summary': { 'type': 'string', 'description': 'one or two sentences: what was committed' },
        'probeFindings': { 'type': 'array', 'items': { 'type': 'string' }, 'description': 'what only a change of a probe, a golden or the memo coverage can settle; empty when nothing' },
        'areas': { 'type': 'array', 'items': { 'type': 'string' }, 'description': 'probe author only: every <Module>/<Area> whose probes changed' },
    },
    'required': ['summary'],
}

AREA = r"[A-Za-z][A-Za-z0-9_]*/[A-Za-z][A-Za-z0-9_]*"


def text(value):
    return isinstance(value, str) and value.strip()


def area_error(areas):
    if not isinstance(areas, list) or not all(isinstance(a, str) and re.fullmatch(AREA, a) for a in areas):
        return "invalid Module/Area in areas"
    if len(set(areas)) != len(areas):
        return "duplicate Module/Area in areas"


def work_error(answer):
    if not isinstance(answer, dict) or not text(answer.get("summary")):
        return "missing or invalid summary"
    if not isinstance(answer.get("unmet", ""), str):
        return "expected a string in unmet"
    for key in ("probeFindings", "areas", "open"):
        values = answer.get(key, [])
        if not isinstance(values, list) or not all(isinstance(v, str) for v in values):
            return f"expected an array of strings in {key}"


def author_error(answer):
    if error := work_error(answer):
        return error
    return area_error(answer.get("areas", []))


def compact(value):
    line = json.dumps(value, ensure_ascii=False, separators=(",", ":"), allow_nan=False)
    # A diagnostic cut between two surrogate halves must still be valid UTF-8 JSON.
    return line.encode("utf-8", "backslashreplace").decode("utf-8")


def utf16_tail(value, limit=300):
    """The previous driver counted UTF-16 code units when shortening diagnostics."""
    data = value[-limit:].encode("utf-16-le", "surrogatepass")
    return data[-2 * limit:].decode("utf-16-le", "surrogatepass")


class DuplicateKey(ValueError):
    pass


def unique_keys(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise DuplicateKey("a key appears twice in one object")
    return result


def finite_number(token):
    value = float(token)
    if not abs(value) < float("inf"):
        raise ValueError("non-finite JSON number")
    return value


def parse_json(text):
    """Reject ambiguous objects and numbers that cannot be written back as JSON."""
    return json.loads(text, object_pairs_hook=unique_keys, parse_constant=finite_number, parse_float=finite_number)


def oracle_path(ran):
    """oracle/README.md, Result. oracle-request prints one multiline document."""
    try:
        reply = parse_json(ran.get("output") or ran.get("json") or ran.get("tail"))
    except (TypeError, ValueError):
        return None
    if isinstance(reply, dict):
        if "holdout_result" in reply:
            path = reply["holdout_result"]
            return path if text(path) else None
        if isinstance(reply.get("id"), str) and re.fullmatch("[a-zA-Z0-9_-]+", reply["id"]):
            return f"oracle/results/{reply['id']}.json"


def oracle_probe_errors(ran, load_sealed, names_holdout):
    """Result v1 (oracle/README.md). Return the repetition flag and repair diagnostics.

    Keep sealed identities only as comparison keys.
    A stopped run's error takes precedence over undecided probes. A repetition
    stop instead sends the decided build errors and crashes back for repair.
    """
    try:
        reply = parse_json(ran.get("output") or ran.get("json") or ran.get("tail"))
    except (TypeError, ValueError):
        return False, {}
    if not isinstance(reply, dict) or "probes" not in reply:
        return False, {}
    repeated = reply.get("repeated_failure") is True
    if "repeated_failure" in reply and (not repeated or ran["exit"] != 4 or not isinstance(reply.get("error"), str)
                                       or not reply["error"]):
        raise ValueError("invalid oracle repeated-failure stop")
    if reply.get("error") is not None and not repeated:
        return False, {}
    path = oracle_path(ran)
    if not path:
        raise ValueError("missing oracle result path")
    sealed = "holdout_result" in reply
    if sealed:
        identifier = reply.get("id")
        if (not isinstance(identifier, str) or not re.fullmatch(r"[a-zA-Z0-9_-]+", identifier)
                or path != f"oracle/results/conformance/holdout/{identifier}.json"):
            raise ValueError("invalid sealed oracle result path")
        reply = load_sealed(path)
        if not isinstance(reply, dict) or reply.get("id") != identifier or reply.get("exit") != ran["exit"]:
            raise ValueError("invalid sealed oracle result")
        if repeated != (reply.get("repeated_failure") is True):
            raise ValueError("inconsistent sealed repeated-failure stop")
        if repeated and (not isinstance(reply.get("error"), str) or not reply["error"]):
            raise ValueError("invalid sealed repeated-failure stop")
        if reply.get("error") is not None and not repeated:
            return False, {}
    probes = reply.get("probes")
    if not isinstance(probes, list):
        raise ValueError("invalid oracle probe list")
    if repeated:
        detail = f"{reply['error']}\nRead the full result: {path}"
        repeated_detail = path if sealed or names_holdout(detail) else detail
    errors, seen = {}, set()
    for probe in probes:
        if (not isinstance(probe, dict) or not isinstance(probe.get("id"), str)
                or not re.fullmatch(rf"{AREA}/[A-Za-z0-9_]+", probe["id"])
                or type(probe.get("holdout")) is not bool or not isinstance(probe.get("status"), str)
                or not isinstance(probe.get("detail"), str) or probe["id"] in seen):
            raise ValueError("invalid or duplicate oracle probe entry")
        seen.add(probe["id"])
        if probe["status"] not in (("build_error", "crash") if repeated else ("error",)):
            continue
        identifier = probe["id"]
        if probe["holdout"]:
            if not sealed:
                raise ValueError("unsealed oracle probe entry")
            key = "sealed:" + digest(identifier)
            errors[key] = path
        elif repeated:
            errors[identifier] = repeated_detail
        else:
            detail = f"{identifier}: {probe['detail']}"
            errors[identifier] = (f"{identifier}: see {path}" if names_holdout(detail) else detail)
    return repeated, errors


def quote(path):
    return "'" + path.replace("'", "'\\''") + "'"


def oracle_record_args(oracle):
    try:
        reply = parse_json(oracle.get("output") or oracle.get("json") or oracle.get("tail"))
    except (TypeError, ValueError):
        return ""
    if isinstance(reply, dict) and "repair_measured" in reply:
        measured = reply["repair_measured"]
        return f" {quote(measured if isinstance(measured, str) else '')} {quote(oracle_path(oracle) or '')}"
    return ""


# harness/review-findings.md, version 5.
def utf16_order(value):
    """value with the keys of every object in the order of their UTF-16 code units, as fix.py sorts them."""
    if isinstance(value, list):
        return [utf16_order(item) for item in value]
    if isinstance(value, dict):
        return {key: utf16_order(value[key]) for key in sorted(value, key=lambda k: k.encode("utf-16-be", "surrogatepass"))}
    return value


# Recoverable findings file statuses from harness/review-findings.md, version 5.
FINDINGS_REFUSED = 3
FINDINGS_DIFFER = 4
FINDINGS_MISSING = 5


class FindingsRetry:
    """A rejected review reconciliation, with diagnostics safe to log."""
    def __init__(self, diagnostic, stop_reason):
        self.diagnostic = diagnostic
        self.stop_reason = stop_reason


def finding_fingerprint(finding, sha256):
    return sha256(canonical(finding).encode("utf-8", "surrogatepass")).hexdigest()


def canonical(findings):
    """The canonical text of harness/review-findings.md: keys in UTF-16 order, no spaces, no \\u escapes."""
    return compact(utf16_order(findings))


def digest(text):
    """FNV-1a 64 over the UTF-16 code units of text, as 16 lowercase hex digits."""
    data = text.encode("utf-16-le", "surrogatepass")
    h = 0xCBF29CE484222325
    for i in range(0, len(data), 2):
        h = ((h ^ (data[i] | data[i + 1] << 8)) * 0x100000001B3) & 0xFFFFFFFFFFFFFFFF
    return "%016x" % h


RAISED_AGAIN = "raisedAgain"
ALREADY_ANSWERED = "alreadyAnswered"
RAISED_AGAIN_REASONS = "raisedAgainReasons"
ALREADY_ANSWERED_CURRENT = "alreadyAnsweredCurrent"
DECLINED_FOR_COUNT = "declinedForCount"
HANDOFF_WORK = {
    **WORK,
    'properties': {
        **WORK['properties'],
        RAISED_AGAIN: { 'type': 'array', 'items': { 'type': 'integer' }, 'description': 'implementer only: numbers of answered probe findings you still raise, empty when none' },
        RAISED_AGAIN_REASONS: { 'type': 'array', 'items': { 'type': 'string' }, 'description': 'implementer only: one sentence per raisedAgain number, in order, on what the earlier answer and subsequent goldens leave unsettled' },
        ALREADY_ANSWERED_CURRENT: { 'type': 'array', 'items': { 'type': 'integer' }, 'description': 'probe author only: the current finding number for each alreadyAnswered number, in order' },
        ALREADY_ANSWERED: { 'type': 'array', 'items': { 'type': 'integer' }, 'description': 'probe author only: prior finding numbers that the present findings raise again' },
    },
}
AUTHOR_WORK = {
    **HANDOFF_WORK,
    'properties': {
        **HANDOFF_WORK['properties'],
        DECLINED_FOR_COUNT: { 'type': 'array', 'items': { 'type': 'object', 'properties': {
            'number': { 'type': 'integer' }, 'probes': { 'type': 'integer' } }, 'required': ['number', 'probes'] },
            'description': 'the current findings declined only for want of an allowance of new probes, each with the number of new probes the goal was understood to give' },
    },
}

# Endings after which a later run goes on with the item.
WAITING = ("waiting-for-oracle", "blocked", "conflict-limit")
MAX_CODEX_CHECK_FAILURES = 8
LONG_RUN_PATHS = (
    "harness/long-run",
    "harness/long_run_client.py",
    "harness/long_run_worker.py",
    "harness/agent-run",
    ".claude/hooks/codex.py",
)
RESUME_PATHS = ("harness/agent-run", ".claude/hooks/codex.py")

REPEAT = "This failure repeated. The previous repair changed nothing of this failure. Reconsider the cause before trying again."


class CodexCheck:
    def __init__(self, paths):
        self.paths = paths
        self.commit = None
        self.failure = None
        self.repeats = 0
        self.failures = 0


def parsed(ran):
    try:
        value = parse_json(ran["json"])
        return value if isinstance(value, dict) else None
    except (KeyError, TypeError, ValueError):
        return None


def finding_number_task(key, available):
    if not available:
        return f"Available finding numbers for {key}: []. Return [] in {key}."
    return (f"Available finding numbers for {key}: {compact(sorted(available))}. "
            f"Use {key} for repeats of these earlier answered findings. Return [] if none repeat. "
            + ("Give one sentence in raisedAgainReasons per number, in order, on what the earlier "
               "answer and subsequent goldens leave unsettled." if key == RAISED_AGAIN else
               "Give the corresponding current finding number in alreadyAnsweredCurrent for each number, in order."))


def finding_number_error(answer, key, available):
    numbers = answer.get(key, [])
    if not isinstance(numbers, list) or any(type(n) is not int or n not in available for n in numbers):
        reason = f"expected an array of available finding numbers in {key}"
    elif len(set(numbers)) != len(numbers):
        reason = f"duplicate finding number in {key}"
    else:
        return None

    def describe(value):
        # Malformed fields can contain arbitrary text, including protected probe details.
        if type(value) in (int, float, bool, type(None)):
            return repr(value)
        return {str: "<string>", list: "<array>", dict: "<object>"}.get(type(value), "<invalid>")

    given = "[" + ", ".join(map(describe, numbers)) + "]" if isinstance(numbers, list) else describe(numbers)
    return f"{reason}. Refused {key}: {given}. {finding_number_task(key, available)}"


def repeat_error(answer, key, available, current=()):
    if error := finding_number_error(answer, key, available):
        return error
    numbers = answer.get(key, [])
    if key == ALREADY_ANSWERED:
        return (finding_number_error(answer, ALREADY_ANSWERED_CURRENT, current)
                or ("expected one alreadyAnsweredCurrent number per alreadyAnswered number"
                    if len(answer.get(ALREADY_ANSWERED_CURRENT, [])) != len(numbers) else None))
    reasons = answer.get(RAISED_AGAIN_REASONS, [])
    if (not isinstance(reasons, list) or len(reasons) != len(numbers)
            or any(not text(reason) or len(reason.splitlines()) != 1 for reason in reasons)):
        return "expected one nonblank sentence in raisedAgainReasons per raisedAgain number"


# harness/item-result.md, an old base under unmet work.
MOVED_BASE = ("This branch lacked commits of main, so the flow rebased it. It now stands on {tip}, "
              "on main at {main}. Points left open:\n{unmet}\n"
              "Do what you can on this revision, commit, and return in unmet only what remains.")


# harness/item-result.md, a finding declined for want of an allowance.
ADR_NUMBER = re.compile(r"\bADR-[0-9]{4}\b")


class Refusal:
    """A finding the probe author declined only for want of new probes, and the texts it was given."""

    def __init__(self, probes, goal, adrs):
        self.probes, self.goal, self.adrs = probes, goal, adrs


class ReopenedFinding(str):
    """A declined finding raised again after the goal or a cited ADR changed; a new finding."""


def adr_sections(decisions, goal):
    """number to section of DECISIONS.md, or None where it has none, for each ADR the goal cites."""
    sections = {}
    for number in sorted(set(ADR_NUMBER.findall(goal))):
        found = re.findall(rf"^## {number}\b.*?(?=^## |\Z)", decisions, re.M | re.S)
        sections[number] = "".join(found).rstrip() or None
    return sections


def probe_sentences(section):
    """The sentences of an ADR's section that speak of probes."""
    # A bullet or paragraph may be wrapped over several lines.
    blocks = [""]
    for line in map(str.strip, section.split("\n")[1:]):
        item = re.match(r"(?:[-*+]|[0-9]+\.)\s+", line)
        if item or not line or line.startswith(("#", "|")):
            blocks.append(line[item.end():] if item else line)
        else:
            blocks[-1] = f"{blocks[-1]} {line}".lstrip()
    return [sentence for block in blocks for sentence in re.split(r"(?<=[.!?])\s+", block)
            if re.search(r"\bprobes?\b", sentence, re.I)]


class NarrowerFinding(str):
    @classmethod
    def from_repeat(cls, finding, number, explanation=None):
        result = cls(finding)
        result.number, result.explanation = number, explanation
        return result


class ProbeExchange:
    def __init__(self, finding, answer, summary):
        self.finding = finding
        self.answer = answer
        self.summary = summary

    def __str__(self):
        return f"{self.finding}\nProbe author's answer:\n{self.answer}"


def work_answer_text(answer):
    fields = []
    for key, value in answer.items():
        if key == "probeFindings" and value:
            fields.extend(f"probeFindings[{index}]:\n{finding}" for index, finding in enumerate(value))
        else:
            fields.append(f"{key}:\n{value if isinstance(value, str) else compact(value)}")
    return "\n".join(fields).encode("utf-8", "backslashreplace").decode("utf-8")


def declined_error(answer, current):
    """current: the finding numbers of the task, those the answer may decline."""
    declined = answer.get(DECLINED_FOR_COUNT, [])
    if not isinstance(declined, list) or any(
            not isinstance(d, dict) or d.keys() != {"number", "probes"} or type(d["number"]) is not int
            or d["number"] not in current or type(d["probes"]) is not int or d["probes"] < 0 for d in declined):
        return (f"expected objects with a current finding number and a count of probes of 0 or more in "
                f"{DECLINED_FOR_COUNT}; the current numbers are {compact(sorted(current))}")
    if len({d["number"] for d in declined}) != len(declined):
        return f"duplicate finding number in {DECLINED_FOR_COUNT}"


def task_bytes(text):
    return len(text.encode("utf-8", "backslashreplace"))


def task_prefix(text, limit):
    return text.encode("utf-8", "backslashreplace")[:limit].decode("utf-8", "ignore")


def with_history(task, heading, entries):
    history = "\n\n".join(entries)
    return f"{task}\n\n{heading}\n{history}" if history else task


def valid_paths(report, item):
    """harness/land-result.md, version 1."""
    paths = report.get("paths")
    return (report.get("item") == item and type(report.get("protected")) is bool
            and isinstance(paths, list) and paths
            and all(isinstance(p, str) and "\0" not in p and
                    all(part not in ("", ".", "..") for part in p.split("/")) for p in paths)
            and len(set(paths)) == len(paths))


class Finished(Exception):
    """End this item, including from inside a repair loop."""


def include_disputes(result, disputes):
    if disputes:
        reason = "\n\n".join(filter(None, [*disputes.values(), result["reason"]]))
        result.update(status="stuck", reason=reason, _end_kind="item")
        result.setdefault("forPlanner", {}).update(status="stuck", reason=reason)
    return result


class ItemStart:
    """Shared item state and repairs for Start and prelanding."""

    def __init__(self, args, steps):
        self.args, self.steps = args, steps
        self.item, self.kind = args["id"], args["kind"]
        self.goal, self.milestone = args["goal"], args["milestone"]
        self.slug = self.item.replace("/", "_")
        self.wt = f".worktrees/{self.slug}"
        # area.py hands over in Oracle, including on a refused request.
        self.phase = "Oracle" if args.get("started") else None
        self.planner = {}
        self.probe_answers = {}
        self.probe_recordings = {}
        self.narrower_used = set()
        # Refusals for want of an allowance by finding number, and the texts the probe author was last given.
        self.declined = {}
        self.handed_goal = self.goal
        self.handed_adrs = {}
        self.disputes = steps.disputes
        # Disputes whose gaps entry Land has seen; they end no run.
        self.settled = {}
        # Classified disputes, number to (gaps file, gap), and those this run asked the implementer to write.
        self.gap_entries = {}
        self.handed = set()
        # An earlier run kept disputes of a closed set.
        self.restored_closed = False
        self.review_round = 0
        self.next_probe_number = 1
        self.work_probe_numbers = set()
        self.open_points = list(args.get("open_points", []))
        self.unmet_points = dict(args.get("startup", {}).get("unmet_points", {}))
        self.sent_exchanges = set()
        self.last_review = ""
        self.review_history = []
        self.review_pending = False
        self.reviewed_state = None
        self.review_exchange = None
        startup = args.get("startup", {})
        self.step = startup.get("step", 0)
        self.conflicts = startup.get("conflicts", 0)
        self.record_conflicts = startup.get("record_conflicts", 0)
        self.early_conflicts = startup.get("early_conflicts", 0)
        self.last_dirty = startup.get("last_dirty")
        self.dirty_warned = startup.get("dirty_warned", False)
        self.start_findings = list(startup.get("start_findings", []))
        self.last_judge = startup.get("last_judge", "")
        # The one rebase of a run for unmet work on an old base.
        self.stale_asked = startup.get("stale_asked", False)
        self.stale_rebasing = False
        self.in_start_rebase = False
        # Golden areas that rebases restored and no caller has taken.
        self.restored_areas = None
        self.codex_checks = startup.get("codex_checks")
        if self.codex_checks is None:
            self.codex_checks = {"long-run": CodexCheck(LONG_RUN_PATHS), "resume": CodexCheck(RESUME_PATHS)}

    def finish(self, status, reason, *, kind=None, failure=None, varying_bases=None):
        result = dict(status=status, item=self.item, branch=f"item/{self.slug}", reason=reason)
        if varying_bases:
            result["varyingBases"] = varying_bases
        if kind:
            result["_end_kind"] = kind
        if failure:
            result["_end_failure"] = failure
        if status == "landed":
            points = [dict(point=point, **decision) for point, decision in self.unmet_points.items()
                      if decision.get("verdict") == "open"]
            if points:
                self.planner.update(item=self.item, status=status, openUnmet=points)
        if self.planner:
            result["forPlanner"] = self.planner
        if status in WAITING and self.probes_closed():
            self.keep_disputes()
            raise Finished(result)
        result = include_disputes(result, self.disputes)
        if result["status"] == "landed" or result["status"] == "stuck" and self.disputes:
            self.steps.drop_disputes(self.item)
        raise Finished(result)

    def stuck(self, reason, *, failure=None):
        self.finish("stuck", reason, failure=failure)

    def defect(self, reason):
        self.finish("stuck", reason, kind="outside")

    def resume_from(self):
        phase, completed = self.steps.resume_from(self.wt, self.kept)
        self.open_points.extend(completed.get("open", []))
        result = dict(completed.get("work_result") or {})
        self.unmet_points.update(result.pop("unmetReview", {}))
        self.planner.update(result)
        return phase

    def completed(self, phase):
        # Resuming at a later phase would skip exchanges held only in this run.
        if self.disputes:
            return
        result = None
        if self.kind in ("app", "fuzz") and "exit" in self.planner:
            result = {key: self.planner[key] for key in ("item", "exit", "result", "fuzz") if key in self.planner}
        elif self.unmet_points:
            result = {"unmetReview": self.unmet_points}
        self.steps.completed(phase, self.wt, self.open_points, result)

    def enter(self, phase):
        self.phase = phase
        self.steps.phase(phase, directory=self.wt if phase != "Start" else None)

    def record_review(self, state, findings, held, must_fix):
        # The reviewer and planner can discuss a sealed finding by its position.
        public = [dict(holdoutFinding=i + 1, mustFix=f["mustFix"]) if i in held else f
                  for i, f in enumerate(findings)]
        exchange = ["Review findings:\n" + compact(public)]
        unchanged = None
        if must_fix and state == self.reviewed_state:
            unchanged = "\n\n".join(["Review returned must-fix findings again on the unchanged tree.",
                                   *exchange, "Earlier review and owner answers:", *self.review_exchange])
        self.reviewed_state = state
        self.review_exchange = exchange
        self.steps.review_exchange = exchange
        self.review_history.append(exchange)
        return unchanged

    def record_review_answer(self, owner, answer):
        answer = work_answer_text(answer)
        if self.steps.names_holdout(self.wt, answer):
            answer = "The answer names a holdout probe and is available to the probe author."
        self.review_exchange.append(f"{owner}'s answer:\n{answer}")

    def step_name(self):
        return f"{self.slug}-{self.step}"

    def run(self, directory, command, capture=False):
        self.step += 1
        return self.steps.shell(self.step_name(), directory, command, self.phase,
                                capture=capture)

    def prompt(self, task, guidance):
        return (f"{task}\nGoal of the item: {self.goal}\nMilestone (for commit subjects): M{self.milestone}"
                f"\n{guidance}\nITEM: {self.item}")

    def worker_handoff(self, task, exchanges, guidance, *, sealed=False):
        task = self.steps.task_history(task, "Probe findings and answers:", exchanges, sealed=sealed)
        for label, message in (("Last review", self.last_review), ("Last judge output", self.last_judge)):
            if message:
                task = with_history(task, label + ":", [self.steps.task_input(message, label.lower())])
        return self.prompt(self.with_open_points(task), guidance)

    def with_open_points(self, task):
        return self.steps.task_history(task, "Open goal points reported by workers:", self.open_points)

    def probe_count_words(self):
        """The counts a closed set's author and reviewer compare with the goal's count."""
        beyond, added = self.steps.probe_counts(self.wt, self.item)
        return (f"\nPublic probes of the branch beyond main: {beyond}; added since the item started with this goal: "
                f"{added}. Where the goal counts probes that may be added, one within that count is open also in "
                "this closed set.")

    def main_text(self, path):
        return self.steps.main_file(self.wt, path)

    def main_goal(self):
        goal = self.steps.main_goal(self.wt, self.item)
        if goal is None:
            self.defect(f"BACKLOG.md on main does not hold exactly one line of {self.item}")
        return goal

    def allowance_words(self):
        """What the ADRs the goal cites say of probes, read from main for the probe author's task."""
        if not ADR_NUMBER.search(self.handed_goal):
            self.handed_adrs = {}
            return ""
        self.handed_adrs = adr_sections(self.main_text("DECISIONS.md"), self.handed_goal)
        said = []
        for number, section in self.handed_adrs.items():
            if section is None:
                said.append(f"{number}: not in DECISIONS.md on main")
            else:
                said.extend(f"{number}: {sentence}" for sentence in probe_sentences(section))
        return with_history("", "What the ADRs the goal cites say of probes, on main:", said)

    def changed_texts(self, number):
        """The goal and cited ADRs on main that differ from those the refusal of `number` was given on."""
        refusal = self.declined.get(number)
        if not refusal or number in self.disputed():
            return ""
        goal = self.main_goal()
        adrs = adr_sections(self.main_text("DECISIONS.md"), goal) if ADR_NUMBER.search(goal) else {}
        changed = [] if goal == refusal.goal else [f"The goal of the item's line, on main now: {goal}"]
        changed.extend(f"{name}, on main now:\n{section}" if section is not None else
                       f"{name} is no longer in DECISIONS.md on main."
                       for name, section in adrs.items() if name in refusal.adrs and section != refusal.adrs[name])
        return "\n".join(changed)

    def reopen(self, raised):
        """`raised` is (number, finding) pairs that bring back answered findings. Gives {index: new finding}
        for those that are new, since the texts their refusal was given on changed.

        One refusal can stand under several numbers. A new finding takes the place of all of them, so that
        a second return is classed by the rules for findings that come back."""
        groups = {}
        for index, (number, _) in enumerate(raised):
            if refusal := self.declined.get(number):
                groups.setdefault(refusal, []).append(index)
        renewed = {}
        for refusal, indexes in groups.items():
            numbers = [number for number, other in self.declined.items() if other is refusal]
            changed = self.changed_texts(raised[indexes[0]][0])
            said = [raised[index][1] for index in indexes] + [self.probe_answers[number].finding for number in numbers]
            if not changed or self.steps.names_holdout(self.wt, "\n".join(said)):
                continue
            for number in numbers:
                del self.declined[number], self.probe_answers[number]
                self.work_probe_numbers.discard(number)
            self.handed_goal = self.main_goal()
            for index in indexes:
                renewed[index] = ReopenedFinding(
                    f"{raised[index][1]}\nThis raises a finding declined only for want of an allowance, when the goal "
                    f"was understood to give {refusal.probes} new probes. These texts changed since, so it is new: "
                    f"answer it with the probe, or that the count is used up.\n{changed}")
        return renewed

    def probes_closed(self):
        """PROMPT.md §7.6, "Bound of the review"."""
        return self.restored_closed or self.kind in ("fix", "app") or self.review_round >= 2

    def disputed(self):
        return self.disputes.keys() | self.settled.keys()

    def keep_disputes(self):
        """Disputes of a closed set outlive the run (harness/item-result.md, kept disputes)."""
        reasons = {**self.settled, **self.disputes}
        if reasons and self.probes_closed():
            self.steps.keep_disputes(self.item, [[number, reasons[number], self.gap_entries.get(number)]
                                                 for number in sorted(reasons)])

    def restore_disputes(self):
        for number, reason, entry in self.steps.kept_disputes(self.item):
            self.disputes[number] = reason
            if entry:
                self.gap_entries[number] = tuple(entry)
            self.restored_closed = True
            self.next_probe_number = max(self.next_probe_number, number + 1)

    def record_dispute(self, number, finding, explanation=None, *, followup=None):
        parts = [f"answered probe finding raised again: {finding}"]
        if explanation:
            parts.append(explanation.strip())
        parts.append(f"Probe author's answer:\n{self.probe_answers[number].summary}")
        if followup:
            parts.append(f"Probe author's additional answer:\n{followup}")
        reason = "\n".join(parts)
        if self.steps.names_holdout(self.wt, reason):
            self.stuck("a repeated probe finding names a holdout probe")
        self.disputes[number] = reason.encode("utf-8", "backslashreplace").decode("utf-8")
        self.keep_disputes()

    def collect_implementer_disputes(self, answer, before):
        """Record the disputes of the answer and give the findings it raised that are new again."""
        if any(isinstance(reason, WithheldFinding) for reason in answer.get(RAISED_AGAIN_REASONS, [])):
            self.author("Read the withheld reasons for raising answered probe findings again. "
                        "Acknowledge them by area in summary. The flow records the disputes separately.",
                        sealed=True)
        raised, withheld = [], []
        for number, explanation in zip(answer.get(RAISED_AGAIN, []),
                                       answer.get(RAISED_AGAIN_REASONS, [])):
            finding = self.probe_answers[number].finding
            hidden = isinstance(finding, WithheldFinding) or isinstance(explanation, WithheldFinding)
            (withheld if hidden else raised).append((number, finding, explanation))
        # Before reopening, which drops the old answers.
        for dispute in withheld:
            self.record_dispute(*dispute)
        renewed = self.reopen([(number, f"{finding}\n{explanation.strip()}")
                               for number, finding, explanation in raised])
        for index, dispute in enumerate(raised):
            if index not in renewed:
                number, finding, explanation = dispute
                if narrower := self.narrower_finding(number, finding, explanation):
                    renewed[index] = narrower
                else:
                    self.record_dispute(*dispute)
        reopened = list(renewed.values())
        if (answer.get(RAISED_AGAIN) and not reopened and not answer.get("probeFindings") and not answer.get("open")
                and before == self.steps.branch_tip(self.wt) and not self.probes_closed()):
            self.stuck("")
        return reopened

    def records_apps(self):
        return self.kind in ("fix", "area") and not self.args.get("baseline")

    def records_private(self):
        """An app item whose goal names private scenarios (harness/app-recordings.md)."""
        return self.kind == "app" and self.steps.private_scenarios_named(self.slug)

    def app_recording_guidance(self):
        """harness/app-recordings.md, version 1."""
        return (f"If the goal needs the oracle's recordings of a test app, write Tests/app-recordings/{self.slug}.json "
                "as harness/app-recordings.md says and commit it with the app. The flow records after your step and "
                "hands you the committed paths, so put what waits for them in open, not unmet. Make no oracle "
                "request and never edit a recording. For colors and pixels of the simulator's screen, name "
                "measurements in the request, whose numbers the flow commits as recorded-pixels.json.")

    def implement(self, task, phase="Work"):
        self.enter(phase)
        given = frozenset(self.work_probe_numbers - self.disputed())

        def validate(answer):
            return (work_error(answer) or open_point_error(self.steps, self.wt, answer)
                    or repeat_error(answer, RAISED_AGAIN, given))

        exchanges = {number: f"Probe finding {number}:\n{exchange}"
                     for number, exchange in self.probe_answers.items() if number in given}
        if self.open_points and self.steps.names_holdout(self.wt, "\n".join(self.open_points)):
            self.stuck("an open goal point names a holdout probe")
        if self.args.get("baseline"):
            task += "\nThis is a baseline repair. Write nothing under Sources/."
        elif phase == "Work":
            task += "\n" + "\n".join((PUBLIC_PROBE_GOAL, KNOWN_GAP_CASES, KNOWN_GAP_IMPLEMENTER,
                                NO_RULE_WAY, SINGLE_PIXEL_WAY, TWO_WAYS_IMPLEMENTER))
            if self.probes_closed():
                task += "\nThe probe set of this item is closed (PROMPT.md §7.6, Bound of the review)."
        if phase == "Work" and self.records_apps():
            task += "\n" + self.app_recording_guidance() + "\n" + UNMET_REVIEW_GUIDANCE
        if phase == "Work" and self.records_private():
            task += "\n" + PRIVATE_SCENARIO_GUIDANCE
        if phase == "Work" and (running := self.steps.running_declarations()):
            task += "\n" + running
        task += "\n" + OBSERVATION_GUIDANCE
        numbers = finding_number_task(RAISED_AGAIN, given)
        task += "\n" + numbers
        delta = self.steps.task_history(task, "New probe findings and answers:",
                             [exchange for number, exchange in exchanges.items() if number not in self.sent_exchanges])
        label = f"implementer: {self.item}"
        before = self.steps.branch_tip(self.wt) if given else None
        done = self.steps.agent("nashi-implementer", delta, self.phase, label,
                                HANDOFF_WORK, validate=validate,
                                fresh_task=self.worker_handoff(task, exchanges.values(), IMPLEMENTER_GOAL))
        refusal = self.steps.refusal
        self.sent_exchanges.update(exchanges)
        reopened = self.collect_implementer_disputes(done, before)

        def with_reopened(answer):
            # An answer asked for again does not take back what an earlier one raised.
            return dict(answer, probeFindings=[*answer.get("probeFindings", []), *reopened]) if reopened else answer

        def still_answered():
            return frozenset(number for number in given - self.disputed() if number in self.probe_answers)

        done = with_reopened(done)

        def left_unmet():
            # After a refused command, findings do not carry the unmet on (ADR-0219).
            return done.get("unmet") and (refusal or not done.get("probeFindings"))

        def give_up():
            if refusal:
                self.steps.stop_refused(refusal, done["unmet"])
            self.stuck(done["unmet"])

        def check_returned():
            if phase != "Work" or not done.get("unmet"):
                return
            for point in unmet_lines(done["unmet"]):
                decision = self.unmet_points.get(point, {})
                # The reviewer decides again on a point that it holds repairable.
                if decision.get("verdict") == "holds" and not decision.get("repairable"):
                    reason = f"Goal unmet: {point}\nReviewer: {decision['reason']}\nImplementer: {done['unmet']}"
                    if self.planner:
                        self.planner.update(status="stuck", reason=reason)
                    self.stuck(reason)

        def ask_again(question, history):
            nonlocal done, given, refusal
            self.open_points.extend(open_points("implementer", done))
            given = still_answered()
            retry_numbers = finding_number_task(RAISED_AGAIN, given)
            retry = f"{question}\n{OBSERVATION_GUIDANCE}\n{retry_numbers}"
            retry_task = f"{task.removesuffix(numbers)}{retry_numbers}\n{history}{question}"
            before = self.steps.branch_tip(self.wt) if given else None
            done = self.steps.agent("nashi-implementer", retry, self.phase, label,
                                    HANDOFF_WORK, validate=validate,
                                    fresh_task=self.worker_handoff(retry_task,
                                        [exchanges[number] for number in exchanges if number in given], IMPLEMENTER_GOAL))
            refusal = self.steps.refusal
            reopened.extend(self.collect_implementer_disputes(done, before))
            done = with_reopened(done)

        if not refusal:
            check_returned()
        if left_unmet() and not refusal:
            ask_again("Could a probe settle what you reported in unmet? "
                      "If so, return it in probeFindings. Otherwise, return the remaining unmet.",
                      "Prior unmet:\n" + self.steps.task_input(done["unmet"], "prior unmet") + "\n")
            if not refusal:
                check_returned()
        # A repair that the stale rebase itself asked for leaves the verdict to the question after it.
        if left_unmet() and not self.stale_rebasing:
            refused_before_rebase = bool(refusal)
            findings = []
            if not self.stale_asked and self.steps.behind_main(self.wt):
                unmet = done["unmet"]
                findings = self.rebase_stale()
                self.enter(phase)
                ask_again(MOVED_BASE.format(tip=self.steps.branch_tip(self.wt),
                                            main=self.steps.main_tip(self.wt),
                                            unmet=self.steps.task_input(unmet, "points left open")), "")
                if not refusal:
                    check_returned()
            if left_unmet():
                if (refused_before_rebase or refusal or phase != "Work" or self.kind not in ("fix", "area")
                        or not self.defer_unmet(done["unmet"])):
                    give_up()
            done = dict(done, probeFindings=[*findings, *done.get("probeFindings", [])])
        self.open_points.extend(open_points("implementer", done))
        if self.review_pending and not self.stale_rebasing:
            response = {"summary": done["summary"], "probeFindings": done.get("probeFindings", [])}
            if done.get("unmet"):
                response["unmet"] = done["unmet"]
            self.record_review_answer("Implementer", response)
            self.review_pending = False
        given = frozenset(number for number in given if number in self.probe_answers)
        return done.get("probeFindings", []), given, done["summary"]

    def defer_unmet(self, unmet):
        if not self.steps.branch_changes(self.wt, []) or not self.steps.clean_for_unmet_review(self.wt):
            return False
        points = unmet_lines(unmet)
        if not points:
            return False
        if self.steps.names_holdout(self.wt, unmet):
            self.stuck("an unmet goal point names a holdout probe")
        built = self.run(self.wt, WORK_BUILD)
        if not built:
            self.defect("the Work build for unmet review gave no answer")
        if built["exit"] != 0:
            self.stuck(f"{unmet}\nWork build failed (exit {built['exit']}): {utf16_tail(built['tail'])}")
        if not self.steps.clean_for_unmet_review(self.wt):
            return False
        for point in points:
            self.unmet_points.setdefault(point, {})
        return True

    def record_codex_check_failure(self, name, check, detail):
        check.failures += 1
        if check.failures >= MAX_CODEX_CHECK_FAILURES:
            self.stuck(f"Codex {name} check reached the limit of {MAX_CODEX_CHECK_FAILURES} failures.\n{detail}")

    def check_codex_sessions(self, *, after_implementer=False):
        for name, check in self.codex_checks.items():
            if repair := self.check_codex_session(name, check, after_implementer):
                return repair
        return None

    def check_codex_session(self, name, check, after_implementer):
        """ADR-0151, ADR-0154 and harness/item-result.md. A pass applies to one commit."""
        if not self.steps.branch_changes(self.wt, check.paths):
            check.commit = check.failure = None
            check.repeats = 0
            return None

        head = self.run(self.wt, "git rev-parse --verify HEAD", True)
        commit = head and head.get("output")
        if not head or head.get("exit") != 0 or not isinstance(commit, str) or not re.fullmatch(
                r"[0-9a-f]{40}|[0-9a-f]{64}", commit):
            self.defect(f"git rev-parse could not identify the commit for the Codex {name} check")
        status = self.run(self.wt, "git status --porcelain --untracked-files=all -- " + " ".join(check.paths), True)
        if not status or status.get("exit") != 0 or not isinstance(status.get("output"), str):
            self.defect(f"git status could not verify the Codex {name} paths are clean")
        if status["output"]:
            detail = (f"Commit or remove uncommitted changes to the Codex {name} paths before judging them.\n"
                      + status["output"])
            self.record_codex_check_failure(name, check, detail)
            return detail
        if not after_implementer and check.commit == commit:
            return None

        check.commit = None
        command = f"harness/agent-run --check-{name}"
        ran = self.run(self.wt, command, True)
        answer = parsed(ran) if ran else None
        exits = {"works": 0, "fails": 1, "undetermined": 75}
        if (not answer or answer.keys() != {"status", "reason"} or not text(answer["reason"])
                or not isinstance(answer["status"], str) or answer["status"] not in exits
                or ran["exit"] != exits[answer["status"]] or ran.get("output") != ran.get("json")):
            self.defect(f"{command} gave no valid result: " +
                       (utf16_tail(ran["tail"]) if ran else "no answer"))
        if answer["status"] == "works":
            check.commit = commit
            check.failure = None
            check.repeats = 0
            return None
        detail = f"{command} printed:\n" + ran["output"]
        if answer["status"] == "undetermined":
            self.finish("blocked", detail)
        reason = answer["reason"]
        check.repeats = check.repeats + 1 if reason == check.failure else 1
        check.failure = reason
        if check.repeats == 3:
            self.stuck(f"Codex {name} check failed the same way three times in a row. " + detail)
        self.record_codex_check_failure(name, check, detail)
        return (f"Fix the Codex {name} failure in the item worktree and commit.\n" + detail
                + ("\n" + REPEAT if check.repeats == 2 else ""))

    def startup_state(self):
        """Carry Start repairs and their counters into the area's Work and Land phases."""
        return dict(step=self.step, conflicts=self.conflicts, record_conflicts=self.record_conflicts,
                    early_conflicts=self.early_conflicts, last_dirty=self.last_dirty,
                    dirty_warned=self.dirty_warned, start_findings=self.start_findings,
                    last_judge=self.last_judge, codex_checks=self.codex_checks, stale_asked=self.stale_asked,
                    unmet_points=self.unmet_points)

    def start_worktree(self):
        self.kept = self.steps.kept_branch(self.slug)
        if not self.kept:
            self.steps.reset_review_rounds(self.item)
            self.steps.drop_disputes(self.item)
            self.steps.keep_probe_recordings(self.item, self.goal, [])
            self.steps.drop_clashes(self.item)
        self.enter("Start")
        # Check stdout separately before the driver combines it with diagnostics.
        command = (f'worktree=$(harness/item start {self.item}) || '
                   '{ code=$?; echo "$worktree"; exit "$code"; }; '
                   '[[ -n "$worktree" ]] || { echo "no worktree printed"; exit 1; }; '
                   f'[[ "$worktree" == "$PWD/{self.wt}" && ! -L "$worktree" && -f "$worktree/.git" ]] || '
                   f'{{ echo "expected worktree {self.wt}"; exit 1; }}')
        started = self.run(".", command)
        if not started:
            self.defect("harness/item start gave no answer")
        if started["exit"] != 0:
            self.defect(f"harness/item start failed (exit {started['exit']}): {utf16_tail(started['tail'])}")
        self.steps.prepare_resume(self.wt, self.kept)
        self.steps.note_goal(self.wt, self.item, self.goal, self.kept)
        return self.kept and self.steps.behind_main(self.wt)

    def rebase_stale(self):
        """Bring an old branch onto main as Start does. Return the probe findings of its repairs."""
        self.stale_asked = self.stale_rebasing = True
        held = len(self.start_findings)
        # A repair inside a rebase can get here. That rebase's caller then records the goldens.
        nested = self.in_start_rebase
        try:
            areas = self.start_rebase()
        finally:
            self.stale_rebasing = False
        findings = self.start_findings[held:]
        del self.start_findings[held:]
        if areas is not None:
            (self.keep_restored if nested else self.goldens_restored)(areas)
        return findings

    def keep_restored(self, areas):
        self.restored_areas = (self.restored_areas or set()) | areas

    def goldens_restored(self, areas):
        """Areas restored by a rebase after Start. A flow that records goldens overrides this."""
        self.keep_restored(areas)

    def start_rebase(self):
        """Rebase onto main. Return the golden areas its conflicts restored, or None."""
        outer, self.in_start_rebase = self.in_start_rebase, True
        try:
            self.rebase_until_clean()
        finally:
            self.in_start_rebase = outer
        areas, self.restored_areas = self.restored_areas, None
        return areas

    def rebase_until_clean(self):
        if self.phase != "Start":
            self.enter("Start")
        while True:
            before = self.steps.branch_tip(self.wt)
            try:
                _, land = self.preland(rebase_only=True)
                if land["status"] == "conflict":
                    self.steps.repaired_start()
                    if (restored := self.owned_rebase(land)) is not None:
                        self.keep_restored(restored)
                    return
            finally:
                self.steps.record_start_rebase(before, self.steps.branch_tip(self.wt))
            if land["status"] == "clean":
                return
            self.steps.repaired_start()
            self.last_judge = self.dirty_repair(land)
            findings, _, _ = self.implement(self.last_judge)
            self.start_findings.extend(findings)
            while repair := self.check_codex_sessions(after_implementer=True):
                self.last_judge = repair
                findings, _, _ = self.implement(repair)
                self.start_findings.extend(findings)
            self.enter("Start")

    def landing_error(self, tool, result, output=None):
        reason = f"{tool}: {result['reason']}" + ("\nOutput: " + output if output else "")
        if result.get("cause") in ("git-lock", "rebase-in-progress", "merge-driver"):
            self.planner.update(status="blocked", reason=reason)
            self.finish("blocked", reason)
        self.defect(reason)

    def preland(self, *, rebase_only=False):
        """Read a result from the shared Start and pre-landing rebase command."""
        option = "--rebase-only " if rebase_only else ""
        ran = self.run(".", f"harness/preland-lints {option}{self.item}", True)
        land = parsed(ran)
        if land is None or ran.get("output") != ran.get("json"):
            detail = f"exit {ran['exit']}: {utf16_tail(ran['tail'])}" if ran else "no answer"
            self.defect(f"harness/preland-lints gave no valid result: {detail}")
        output = text(land.get("output"))
        if output and "\0" in output:
            output = None
        status, code = land.get("status"), ran["exit"]
        if status == "error" and code == 2 and text(land.get("reason")):
            self.landing_error("harness/preland-lints", land, output)
        if rebase_only and status == "clean" and code == 0:
            return code, land
        if not rebase_only and status == "failed" and code == 1 and output:
            return code, land
        if not rebase_only and status == "passed" and code == 0 and output:
            return code, land
        if code == 1 and status == "conflict" and land.get("pending") is True and land.get("item") == self.item:
            return code, land
        if code != 1 or status != "dirty" or not valid_paths(land, self.item):
            self.defect(f"invalid report from harness/preland-lints (exit {code})")
        return code, land

    def owned_rebase(self, report):
        return self.steps.resolve_rebase(self, report)

    def count_conflict(self):
        self.conflicts += 1
        if self.conflicts == 4:
            self.finish("conflict-limit", "four rebase conflicts in one run")

    def count_record_conflict(self):
        """A rebase whose every conflict was in record files (harness/record_files.py)."""
        self.record_conflicts += 1
        if self.record_conflicts == 10:
            self.finish("conflict-limit", "ten rebase conflicts in record files alone in one run")

    def count_early_conflict(self):
        """A rebase whose conflict ended the landing's check (harness/land_trial.py)."""
        self.early_conflicts += 1
        if self.early_conflicts == 10:
            self.finish("conflict-limit", "ten rebase conflicts found during the check in one run")

    def dirty_repair(self, land):
        paths = compact(land["paths"])
        if land["protected"]:
            self.stuck(f"dirty: protected path among {paths}")
        if self.args.get("baseline"):
            self.stuck(f"dirty: baseline item {paths}")
        key = set(land["paths"])
        if self.dirty_warned and key == self.last_dirty:
            self.stuck(f"dirty: same paths three times in a row {paths}")
        self.dirty_warned, self.last_dirty = key == self.last_dirty, key
        keep = ("Commit all of it, unfinished work included, and discard nothing, leaving the worktree clean."
                if self.stale_rebasing else
                "Commit work that belongs to the item and drop any unintended changes, leaving the worktree clean.")
        paths = self.steps.task_input(paths, "uncommitted paths")
        task = f"Landing found uncommitted changes in {paths}. Inspect them in the item worktree. {keep}"
        return task + ("\n" + REPEAT if self.dirty_warned else "")


# Landing check ownership (harness/land-result.md, version 1).
CHECK_SCRIPT = r"(?:tools|harness|\.claude/hooks|harness/git-hooks)/[\w.+-]+"
CHECK_MODULE = r"[A-Za-z][A-Za-z0-9_]*"
CHECK_SMOKE = r" --smoke conformance/SMOKE\.txt"
CHECK_PROBES = (rf"tools/conform(?:{CHECK_SMOKE}| --changed {CHECK_MODULE}(?:,{CHECK_MODULE})*"
                rf"(?:{CHECK_SMOKE})?(?: --area {CHECK_MODULE}/{CHECK_MODULE})?)")
CHECK_FUZZ = rf"tools/conform --fuzz {CHECK_MODULE} --check"


def _api_docs_owner(_command, detail, _holdout):
    if re.fullmatch(r"api-docs-check: [\w]+/[\w]+: .+ has no compile probe", detail):
        return "probe-author"
    return "spec-author"


def _path_lint_owner(_command, detail, _holdout):
    prefixes = ("lint-integrity: ", "license-check: ", "thirdparty-similarity: ")
    for prefix in prefixes:
        if detail.startswith(prefix):
            detail = detail.removeprefix(prefix).removeprefix("cannot check: ")
            break
    path = detail.partition(":")[0]
    if path.startswith(("docs/spec/", "docs/spec ", "api-docs/")):
        return "spec-author"
    if path.startswith(("conformance/probes/", "conformance/holdout/", "conformance/goldens/")):
        return "probe-author"
    return "implementer"


def _script_mode_owner(command, detail, _holdout):
    if detail == f"lint: {command} has a shebang but is not executable":
        return "implementer"


CHECK_OWNERS = {
    r"tools/api-docs-check --check": _api_docs_owner,
    r"tools/(?:lint-integrity|license-check|thirdparty-similarity)|harness/holdout-names-check": _path_lint_owner,
    r"tools/conform --(?:goldens|target-areas)|tools/gen-registry --check": "probe-author",
    r"tools/build --build-tests|tools/conform --optional-libraries": "implementer",
    r"conformance/ProbeKit/check-suites(?: --self-test| [A-Za-z0-9_]+(?: [A-Za-z0-9_]+)*)": "implementer",
    r"tools/api-usage/run --check docs/api-usage\.md": "implementer",
    r"harness/adr-purpose|harness/record_files\.py --check|tools/(?:claudemd-check|hook-test|readme-check)": "implementer",
    r"tools/clone-apps(?: --(?:check|self-test))?|tools/gen-registry --self-test|tools/conform --selftest": "implementer",
    r"tools/check --validate-flaky-list": "implementer",
    r"python3 -B -m unittest discover -s fuzz/minimize/tests": "implementer",
    # Only a sealed landing report distinguishes a holdout ratchet from other area failures.
    CHECK_PROBES: lambda _command, _detail, holdout: "probe-author" if holdout else "implementer",
    CHECK_FUZZ: "implementer",
    rf"bash -n {CHECK_SCRIPT}": "implementer",
    r"""python3 -B -c 'import sys; compile\(open\(sys.argv\[1\]\).read\(\), sys.argv\[1\], "exec"\)' """ + CHECK_SCRIPT: "implementer",
    r"python3 -B tools/api-usage/Tests/test_coverage\.py": "implementer",
    r"python3 oracle/OracleHost/pytests/test_run\.py": "implementer",
    r"python3 harness/tests/test_oracle_app_(?:tree|scenario|launch)\.py(?: --live)?": "implementer",
    r"python3 toolchain/(?:tests/test_(?:fetch|build)|acceptance/runner-tests/test_run)\.py": "implementer",
    (r"python3 harness/tests/test_(?:api_docs_merge|lines_merge|appends_merge|adr_number|adr_purpose|long_run"
     r"|next_work|run_priority|oracle_goldens|findings_holdout|holdout_names_check|r2_exists|quarantined_probe_repair"
     r"|thirdparty_similarity|dispatch|land_builds|land_groups|profiler|role_handoffs|flaky_tests|flaky_loop|build_tools_silent|record_files|land_records|land_listed|land_trial)\.py"): "implementer",
    r"python3 harness/tests/test_dispatch\.py ConsoleNameTests": "implementer",
    r"python3 -B harness/tests/test_(?:api_docs_check|module_cache|build_units|build_kinds|first_build|private_text|hang_limits|check|tests_wait_for_check|dev|fuzz_flow|in_parts|one_test|app_recording|private_scenarios|scenario_assets|hook_state|landing_clashes|overfit_check)\.py": "implementer",
    # The files of harness/tests that tools/check finds by itself (found_tests).
    r"python3 -B harness/tests/test_[a-z0-9_]+\.py": "implementer",
    CHECK_SCRIPT: _script_mode_owner,
}


def check_owner(command, detail="", *, holdout=False):
    """Return the owner of a listed check, or None for a new check."""
    for pattern, owner in CHECK_OWNERS.items():
        if re.fullmatch(pattern, command):
            return owner(command, detail, holdout) if callable(owner) else owner
    return None
