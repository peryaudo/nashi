# SPDX-License-Identifier: Apache-2.0
"""Pure helpers shared by the flows and the review findings check."""
import json
import re

# Git markers shared by the agent-step.md runner and driver.
RESUMABLE_GIT_OPERATIONS = {
    "rebase-merge": "rebase", "rebase-apply": "rebase", "MERGE_HEAD": "merge",
    "CHERRY_PICK_HEAD": "cherry-pick", "REVERT_HEAD": "revert",
    "sequencer": "sequenced cherry-pick or revert",
}

QUARANTINED = 'A probe listed in conformance/quarantine.txt, or for the holdout in conformance/goldens/_holdout/quarantine.txt, is never edited in place: the oracle refuses a golden for an id either list holds. Discard it with `tools/conform --discard <Module>/<Area>/<name>`, commit what the tool changed, and give up what it asked or ask it under a new name (ADR-0059, ADR-0075). For an unquarantined probe that crashed or timed out, repair it in place or discard it with the same command. Discard only if the last cached answer for the current source was a crash or timeout, no request for the probe or its area is outstanding, and neither set has ever held a golden or a passing line for the id, including in the history of the branch and main (ADR-0108, ADR-0109). Repair in place a probe that did not build.'


UNMET = ("In unmet, state what you could not do of the work this step was given, and why later phases "
         "cannot go on from it. What a later phase supplies is never unmet.")
AUTHOR_GOAL = UNMET + " In open, list any points of the item's goal that a later phase still has to make true or verify."
INITIAL_AUTHOR_GOAL = AUTHOR_GOAL + " The oracle has not run. Missing goldens and unverified probes belong in open."
IMPLEMENTER_GOAL = UNMET + " In open, list any points of the item's goal that only the landing's judges can verify."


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
        'cappedCommand': { 'type': 'string', 'description': 'a command that hit the four-minute cap and must be run by the flow; empty when none' },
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
    command = answer.get("cappedCommand", "")
    if command != "" and (not text(command) or "\0" in command):
        return "invalid cappedCommand"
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


def unique_keys(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError("a key appears twice in one object")
    return result


def finite_number(token):
    value = float(token)
    if not abs(value) < float("inf"):
        raise ValueError("non-finite JSON number")
    return value


def parse_json(text):
    """Reject ambiguous objects and numbers that cannot be written back as JSON."""
    return json.loads(text, object_pairs_hook=unique_keys, parse_constant=finite_number, parse_float=finite_number)


# harness/review-findings.md, version 3.
def utf16_order(value):
    """value with the keys of every object in the order of their UTF-16 code units, as fix.py sorts them."""
    if isinstance(value, list):
        return [utf16_order(item) for item in value]
    if isinstance(value, dict):
        return {key: utf16_order(value[key]) for key in sorted(value, key=lambda k: k.encode("utf-16-be", "surrogatepass"))}
    return value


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
