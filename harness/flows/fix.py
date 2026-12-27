# SPDX-License-Identifier: Apache-2.0
"""Implement, review, repair and land one item (harness/item-result.md, version 1)."""
import re

from flow_common import (ALREADY_ANSWERED, ALREADY_ANSWERED_CURRENT, AREA, AUTHOR_GOAL, AUTHOR_WORK, DECLINED_FOR_COUNT, HANDOFF_WORK,
                         HoldoutAnswer, NarrowerFinding, Refusal, ReopenedFinding, declined_error,
                         QUARANTINED, REPEAT, TASK_LIMIT_BYTES, WORK, FINDINGS_REFUSED, FINDINGS_DIFFER, FINDINGS_MISSING, FindingsRetry, Finished, ItemStart, ProbeExchange, WithheldFinding,
                         WORK_BUILD, area_error,
                         author_error, canonical, check_owner, compact, digest, finding_number_task, repeat_error,
                         open_point_error, open_points, oracle_path, oracle_record_args, parse_json, parsed, quote, text, utf16_tail, valid_paths,
                         task_prefix, unmet_note_path, with_history, work_answer_text, work_error)

# Standalone fixes start at Work on any doubt. An area handoff uses the
# area's selected phase. See harness/item-result.md. Land is always required.
META = {
    'name': 'fix',
    'description': 'One fix, fuzz or app item: build, implement (or run), review, apply findings, land',
    'whenToUse': 'BACKLOG items of kind fix, fuzz or app. args: {id, kind, goal, milestone}. Returns {status: landed|stuck|blocked|waiting-for-oracle|conflict-limit, item, branch, reason, forPlanner?} (harness/item-result.md, version 1). The area workflow runs it for its implement-review-land part.',
    'phases': [{ 'title': 'Start' }, { 'title': 'Spec and probes' }, { 'title': 'Oracle' }, { 'title': 'Work' }, { 'title': 'Review' }, { 'title': 'Land' }],
}

HOLDOUT_NAMES_LINT = "harness/holdout-names-check"

HOLDOUT_AUTHOR_WORK = {
    **AUTHOR_WORK,
    "properties": {
        **AUTHOR_WORK["properties"],
        "coveringProbes": {
            "type": "array", "items": {"type": "string"},
            "description": "Existing public probe IDs covering omitted landing repair areas",
        },
    },
}

FINDING_LOCATIONS = ['code', 'probe', 'other']
FINDINGS_CHECK_FAILURE = "the check of the review findings for holdout probe names gave no valid answer: "
REVIEW = {
    'type': 'object',
    'properties': { 'findings': { 'type': 'array', 'items': { 'type': 'object', 'properties': {
        'file': { 'type': 'string' }, 'line': { 'type': 'integer' }, 'problem': { 'type': 'string' }, 'mustFix': { 'type': 'boolean' }, 'where': { 'type': 'string', 'enum': FINDING_LOCATIONS },
        'gaps': { 'type': 'string', 'description': 'the gaps file of a finding the closed probe set bars' },
        'gap': { 'type': 'string', 'description': 'with gaps: the unverified behavior, public, without holdout names, source or values' },
        'repeated': { 'type': 'boolean', 'description': 'raised and answered before, with no new golden, test result or changed line that bears on it' },
        'declined': { 'type': 'integer', 'description': 'the number of the probe finding, declined for want of an allowance and listed in the task, that this finding raises again' },
    }, 'required': ['file', 'problem', 'mustFix', 'where'] } },
        'withdrawals': {'type': 'array', 'items': {'type': 'object', 'properties': {
            'finding': {'type': 'object', 'description': 'the exact earlier finding being withdrawn'},
            'reason': {'type': 'string', 'description': 'one sentence explaining the withdrawal'},
        }, 'required': ['finding', 'reason']}},
        'unmetVerdicts': {'type': 'array', 'items': {'type': 'object', 'properties': {
            'number': {'type': 'integer'},
            'verdict': {'type': 'string', 'enum': ['holds', 'open']},
            'reason': {'type': 'string'},
            'file': {'type': 'string', 'description': 'For open, the gaps file, memo or DECISIONS.md'},
            'repairable': {'type': 'boolean', 'description': 'For holds, true if the implementer can still repair it in this run'},
        }, 'required': ['number', 'verdict', 'reason']}},
    },
    'required': ['findings'],
}


# The classes of a dispute (harness/item-result.md). Only the first lets the item go on.
PROBE_ONLY = 'probe-only'
CLASSIFICATION = {
    'type': 'object',
    'properties': { 'disputes': { 'type': 'array', 'items': { 'type': 'object', 'properties': {
        'number': { 'type': 'integer' },
        'class': { 'type': 'string', 'enum': [PROBE_ONLY, 'violation', 'crash', 'lost-data', 'wrong-result'] },
        'gaps': { 'type': 'string', 'description': 'probe-only: the gaps file of the area' },
        'gap': { 'type': 'string', 'description': 'probe-only: the behavior left open, without holdout names, source or values' },
    }, 'required': ['number', 'class'] } } },
    'required': ['disputes'],
}


AREA_OF_FILE = re.compile(
    r"(?:^|/)(?:conformance/(?:probes|holdout|goldens(?:/_holdout)?|regressions)/([A-Za-z0-9_][^/\s]*/[A-Za-z0-9_][^/\s]*)/"
    r"|docs/spec/([A-Za-z0-9_][^/\s]*/[A-Za-z0-9_][^/\s]*)\.md\Z)")
GAPS_FILE = re.compile(r"docs/known-gaps/" + AREA + r"\.md")
DECLINED_WORDS = ("\nWhen you refuse a finding only for want of an allowance of new probes, not for the matter itself, "
                  "list it in declinedForCount with its current finding number and the number of new probes you "
                  "understood the goal to give (0 when none). Leave out one you decline for its matter.")
CLOSED_SET = ("\nThe probe set of this item is closed (PROMPT.md §7.6, Bound of the review): add no probe and ask for "
              "none unless the item goal names or counts it. Repair the probes the branch holds. Write what would need "
              "a probe beyond the goal or an oracle request into docs/known-gaps/<Module>/<Area>.md as open, not "
              "verified against the oracle. Answer a finding that needs a recording with the probe, or by saying that "
              "the goal's count is used up, never with \"closed\" alone.")
FUZZ_LIMIT = 10
# Public probes the probe author may add for overfit failures in one run of an item.
OVERFIT_PROBE_LIMIT = 15
# Repairs of one goal point that the reviewer holds and calls repairable (ADR-0404, decision (4)).
UNMET_REPAIR_LIMIT = 4
OVERFIT_TASK = (
    "The {judged} failed the overfit rule of PROMPT.md §7.4 for {areas}. Compare the public and holdout sets of "
    "each with its spec memo, and add public probes for the inputs and rules that the public set leaves out: "
    "at most {left}, each with inputs of its own, never ones taken from a holdout probe. The probe set is open "
    "for these probes alone, also where it is closed. Change no probe or golden that the branch holds, in either "
    "set. No file, name, comment or commit message may say a word of the holdout set. Commit, and return in areas "
    "the areas that got a probe. Nothing else of your answer is passed on. If the public set leaves nothing out, "
    "commit nothing and return an empty areas array.")
# Landings repeated in a row when only tests listed as flaky failed (harness/item-result.md).
LISTED_RELANDINGS = 3
# Landings repeated in a row when only failures that main has repaired since were left.
REPAIRED_RELANDINGS = 2
# The groups of each version of harness/failure-origin's answer (failure-origin.md, "Answer
# versions"); the flow asks for the last. The first three groups are always there.
ORIGIN_VERSION = 3
ORIGIN_FORMS = {1: ("item", "main", "varying"),
                2: ("item", "main", "varying", "listed"),
                3: ("item", "main", "varying", "listed", "repaired")}
# How long a landing waits in all for a clean root checkout, over its attempts (land-result.md).
ROOT_WAIT_TOTAL_S = 3600
# Seed range and planner result limits are in fuzz/minimize/README.md and harness/item-result.md.
FUZZ_MODULE = r"[A-Za-z][A-Za-z0-9_]*"
FUZZ_CASE = r"[A-Za-z0-9_][A-Za-z0-9_.-]{0,59}"
FUZZ_REGRESSION_CASE = r"[A-Za-z0-9_][A-Za-z0-9_.-]{0,79}"


def fuzz_report(ran):
    # fuzz/minimize/README.md. Progress lines precede the final JSON object.
    output = ran.get("output") or ran.get("json") or ran.get("tail", "")
    try:
        report = parse_json(output[output.rfind("\n{") + 1:])
    except (ValueError, RecursionError):
        return None
    return report if isinstance(report, dict) else None


def diff_path(path):
    if not isinstance(path, str) or not path.endswith(".json") or not path.isprintable():
        return False
    return all(part not in ("", ".", "..") for part in path.split("/"))


PROBE_REPEAT = ("The previous repair changed nothing of this failure. Each named probe must be changed, "
                "discarded with `tools/conform --discard` when allowed below, or answered with the reason it cannot be.")


def review_error(answer):
    if not isinstance(answer, dict) or not isinstance(answer.get("findings"), list):
        return "missing or invalid findings array"
    for index, finding in enumerate(answer["findings"]):
        if not isinstance(finding, dict):
            return f"findings[{index}] must be an object"
        for key in ("file", "problem"):
            if not isinstance(finding.get(key), str):
                return f"findings[{index}].{key} must be a string"
        if type(finding.get("mustFix")) is not bool:
            return f"findings[{index}].mustFix must be a boolean"
        if finding.get("where") not in FINDING_LOCATIONS:
            return f"invalid or missing findings[{index}].where"
        if "line" in finding and type(finding["line"]) is not int:
            return f"findings[{index}].line must be an integer"
        if type(finding.get("repeated", False)) is not bool:
            return f"findings[{index}].repeated must be a boolean"
        if "declined" in finding and type(finding["declined"]) is not int:
            return f"findings[{index}].declined must be an integer"
        if "gaps" in finding and not (isinstance(finding["gaps"], str) and GAPS_FILE.fullmatch(finding["gaps"])):
            return f"findings[{index}].gaps must be docs/known-gaps/<Module>/<Area>.md"
        if "gaps" in finding and not (isinstance(finding.get("gap"), str) and finding["gap"].strip()):
            return f"findings[{index}].gap must state what is unverified"


def unmet_verdict_error(answer, points):
    verdicts = answer.get("unmetVerdicts", [])
    if not isinstance(verdicts, list):
        return "unmetVerdicts must be an array"
    required = {number for number, decision in points.items() if not decision}
    seen = set()
    for entry in verdicts:
        if not isinstance(entry, dict):
            return "each unmet verdict must be an object"
        number = entry.get("number")
        if (type(number) is not int or number not in points or number in seen
                or points[number].get("verdict") == "open"):
            return "each unmet verdict must give a distinct pending or held point number"
        seen.add(number)
        verdict = entry.get("verdict")
        if verdict not in ("holds", "open") or not text(entry.get("reason")):
            return "each unmet verdict needs holds or open and a reason"
        fields = {"number", "verdict", "reason"}
        if verdict == "open":
            fields.add("file")
            if not unmet_note_path(entry.get("file")):
                return "an open unmet verdict needs a gaps file, memo or DECISIONS.md"
        elif "repairable" in entry:
            fields.add("repairable")
            if type(entry["repairable"]) is not bool:
                return "repairable of an unmet verdict must be true or false"
        if entry.keys() != fields:
            return "unexpected fields in unmet verdict"
    if required - seen:
        return "missing verdicts for unmet points " + compact(sorted(required - seen))


def classification_error(answer, numbers):
    if not isinstance(answer, dict) or not isinstance(answer.get("disputes"), list):
        return "missing or invalid disputes array"
    seen = set()
    for index, entry in enumerate(answer["disputes"]):
        if not isinstance(entry, dict):
            return f"disputes[{index}] must be an object"
        number = entry.get("number")
        if type(number) is not int or number not in numbers or number in seen:
            return f"disputes[{index}].number must be one of the dispute numbers, each once"
        seen.add(number)
        if entry.get("class") not in CLASSIFICATION["properties"]["disputes"]["items"]["properties"]["class"]["enum"]:
            return f"invalid or missing disputes[{index}].class"
        if entry["class"] == PROBE_ONLY:
            if not (isinstance(entry.get("gaps"), str) and GAPS_FILE.fullmatch(entry["gaps"])):
                return f"disputes[{index}].gaps must be docs/known-gaps/<Module>/<Area>.md"
            if not text(entry.get("gap")):
                return f"disputes[{index}].gap must state what is open"


class History:
    """ADR-0122. Two successive repeats mean the worker already got the warning."""

    def __init__(self):
        self.seen = set()
        self.previous = None
        self.warned = False

    def record(self, units):
        current = frozenset(map(tuple, units))
        repeat = current in self.seen or (self.previous is not None and self.previous <= current)
        self.seen.add(current)
        self.previous = current
        if repeat and self.warned:
            return "stuck"
        self.warned = repeat
        return "warn" if repeat else "new"


class Item(ItemStart):
    def __init__(self, args, steps):
        super().__init__(args, steps)
        self.probe_recordings = {}
        self.narrower_used = set()

    def finish(self, status, reason, **kwargs):
        if status == "landed":
            self.steps.keep_probe_recordings(self.item, self.goal, [])
        super().finish(status, reason, **kwargs)

    def disputed(self):
        numbers = super().disputed()
        roots = {self.probe_recordings[number]["root"] for number in numbers if number in self.probe_recordings}
        return numbers | {number for number, record in self.probe_recordings.items() if record["root"] in roots}

    def narrower_finding(self, number, finding, explanation=None):
        recording = self.probe_recordings.get(number)
        if (recording and not isinstance(finding, WithheldFinding)
                and recording["root"] not in self.narrower_used
                and not self.steps.names_holdout(self.wt, f"{finding}\n{explanation}")
                and (recording["recorded"] or
                     self.steps.new_probe_goldens(self.wt, recording["tip"], recording["areas"]))):
            return NarrowerFinding(finding, number, explanation)
        return None

    def remember_probe_recordings(self):
        self.steps.keep_probe_recordings(self.item, self.goal, [
            dict(record, number=number, finding=self.probe_answers[number].finding,
                 answer=self.probe_answers[number].answer, summary=self.probe_answers[number].summary,
                 used=record["root"] in self.narrower_used)
            for number, record in self.probe_recordings.items() if number in self.probe_answers
            and (number not in self.disputed() or record["root"] in self.narrower_used)
        ])

    def restore_probe_recordings(self):
        for record in self.steps.kept_probe_recordings(self.item, self.goal):
            number = record["number"]
            if self.steps.names_holdout(self.wt, "\n".join(record[key] for key in ("finding", "answer", "summary"))):
                self.stuck("a kept probe exchange names a holdout probe")
            self.probe_answers[number] = ProbeExchange(record["finding"], record["answer"], record["summary"])
            self.work_probe_numbers.add(number)
            self.probe_recordings[number] = record
            if record["used"]:
                self.narrower_used.add(record["root"])
            self.next_probe_number = max(self.next_probe_number, number + 1)

    def author(self, task, *, oracle_repair=False, shared_answer=False, sealed=False, coverage_error=None,
               current=None, review_holdouts=False):
        if self.phase != "Spec and probes":
            self.enter("Spec and probes")
        if oracle_repair:
            task += "\n" + QUARANTINED

        if allowance := self.allowance_words():
            task += "\n" + self.steps.task_input(allowance, "probe allowance guidance")
        available = frozenset(self.probe_answers.keys() - self.disputed()) if current else frozenset()
        task += "\n" + finding_number_task(ALREADY_ANSWERED, available)

        def validate(answer):
            reason = author_error(answer)
            if reason:
                return reason
            finding_answer = {key: value for key, value in answer.items() if key != "open"}
            if shared_answer and self.steps.names_holdout(self.wt, work_answer_text(finding_answer)):
                return HoldoutAnswer("the probe author's answer names a holdout probe")
            return (repeat_error(answer, ALREADY_ANSWERED, available, current or ())
                    or declined_error(answer, current or ())
                    or (coverage_error(answer) if coverage_error and not answer.get("unmet") else None)
                    or open_point_error(self.steps, self.wt, answer))

        exchanges = (f"Probe finding {number}:\n{exchange}" for number, exchange in self.probe_answers.items()
                     if number not in self.disputed())
        handoff_task = task if oracle_repair else f"{task}\n{QUARANTINED}"
        answer = self.steps.agent("nashi-probe-author", task, self.phase, f"probe-author: {self.item}",
                                  HOLDOUT_AUTHOR_WORK if sealed else AUTHOR_WORK, validate=validate,
                                  fresh_task=self.worker_handoff(handoff_task, exchanges, AUTHOR_GOAL, sealed=True),
                                  sealed="review" if review_holdouts else sealed)
        if unmet := answer.get("unmet"):
            if current is not None:
                return answer
            self.stuck(unmet)
        self.open_points.extend(open_points("probe-author", answer))
        return answer

    def ask_reopened(self, authored, current, author_args):
        """Hand the author again, as new, each finding it matched with a declined one whose texts changed.

        Returns the two answers as one, and the texts of the second for the numbers it was about."""
        if authored.get("unmet"):
            return authored, {}
        pairs = list(zip(authored.get(ALREADY_ANSWERED, []), authored.get(ALREADY_ANSWERED_CURRENT, [])))
        # A finding that names a holdout probe is handled as any other finding.
        withheld = {self.declined.get(number) for number, match in pairs
                    if isinstance(current.get(match), WithheldFinding)}
        raised = [(number, match) for number, match in pairs
                  if match in current and self.declined.get(number) not in withheld]
        renewed = self.reopen([(number, current[match]) for number, match in raised])
        again = {raised[index][1]: finding for index, finding in renewed.items()}
        if not again:
            return authored, {}
        current.update(again)
        second = self.author(
            "These current findings raise findings you declined only for want of an allowance, and the texts they "
            "were declined on changed. They are new: answer each in the probes or the spec memo with the probe, or "
            "by saying that the count is used up, and commit. Return every Module/Area needing an oracle request "
            "in areas.\n" + self.steps.task_input(compact(list(again.values())), "reopened probe findings", sealed=True)
            + f"\nCurrent finding numbers in order: {compact(list(again))}."
            + self.probe_count_words() + DECLINED_WORDS, current=again, **author_args)
        kept = [(number, match) for number, match in pairs if match not in again]
        kept += zip(second.get(ALREADY_ANSWERED, []), second.get(ALREADY_ANSWERED_CURRENT, []))
        merged = dict(authored, **{key: second[key] for key in ("unmet",) if key in second})
        merged.update({
            "summary": f"{authored['summary']}\n{second['summary']}",
            "areas": list(dict.fromkeys([*authored.get("areas", []), *second.get("areas", [])])),
            "open": [*authored.get("open", []), *second.get("open", [])],
            ALREADY_ANSWERED: [number for number, _ in kept],
            ALREADY_ANSWERED_CURRENT: [match for _, match in kept],
            DECLINED_FOR_COUNT: [d for d in authored.get(DECLINED_FOR_COUNT, []) if d["number"] not in again]
                                + second.get(DECLINED_FOR_COUNT, []),
        })
        return merged, dict.fromkeys(again, (self.handed_goal, self.handed_adrs))

    def check_goldens(self):
        return self.run(self.wt, "tools/conform --goldens", True)

    def repair_sources(self):
        """harness/repair-sources.md, version 2. A holdout label names only its area."""
        ran = self.run(self.wt, "../../harness/repair-sources", True)
        if not ran or ran.get("exit") != 0 or not isinstance(ran.get("output"), str):
            return None
        sources, public_ids = {}, set()
        for line in ran["output"].split("\n"):
            match = re.fullmatch(r"([0-9a-f]{64}) (" + AREA + r"(/[A-Za-z0-9_]+)?)", line)
            if not match:
                return None
            key, label, name = match.groups()
            if key in sources or label in public_ids:
                return None
            if name:
                public_ids.add(label)
            sources[key] = label
        return sources

    def require_goldens(self, check):
        previous = {}
        while check and check["exit"] == 1:
            if None in self.oracle_paths:
                self.stuck(f"missing oracle result path after tools/conform --goldens failed:\n{check['tail']}")
            missing = self.repair_sources()
            if not missing:
                self.defect("harness/repair-sources gave no valid answer")
            repeated = {}
            for key, label in missing.items():
                if previous.get(key):
                    self.stuck(f"golden still missing after repair, committed area trees unchanged for {label}")
                if key in previous:
                    repeated[label] = True
            previous = {key: key in previous for key in missing}
            warning = PROBE_REPEAT + " Repeated: " + ", ".join(repeated) if repeated else ""
            source = ("Read the full oracle results (from the repository root):\n" + "\n".join(self.oracle_paths)
                      if self.oracle_paths else "No oracle request has run yet.")
            repaired = self.author(
                "Discard each quarantined probe from the request. For the others, repair in place any probe that did not build. "
                "Repair or discard a probe that crashed or timed out under the conditions below.\n"
                "Commit and return in areas every Module/Area needing an oracle request, including any still missing goldens.\n"
                f"{warning}\n{source}\ntools/conform --goldens:\n"
                + self.steps.task_input(check.get("output") or check["tail"], "golden check diagnostics", sealed=True),
                oracle_repair=True)
            self.request_goldens(repaired.get("areas", []))
            check = self.check_goldens()
        if not check:
            self.defect("tools/conform --goldens gave no answer")
        if check["exit"] != 0:
            self.stuck(f"tools/conform --goldens failed (exit {check['exit']}):\n{check['tail']}")

    def repair_head(self):
        head = self.run(self.wt, "git rev-parse --verify HEAD", True)
        commit = head and head.get("output")
        if not head or head.get("exit") != 0 or not isinstance(commit, str) or not re.fullmatch(
                r"[0-9a-f]{40}|[0-9a-f]{64}", commit):
            self.defect("git rev-parse could not identify the commit before repair")
        return commit

    def same_repair_trees(self, area, before, after):
        diff = self.run(self.wt, f"git diff --quiet --no-ext-diff {before} {after} -- "
                        f"conformance/probes/{area} conformance/holdout/{area}")
        if not diff or diff.get("exit") not in (0, 1):
            self.defect("git diff could not compare the committed probe trees")
        return diff["exit"] == 0

    def request_area(self, area, oracle):
        """Return probe errors and exit 2 tree refusals to the author and retry.

        A repeated probe error stops with its latest diagnostic. For exit 2
        and repetition stops, stop after two consecutive repairs leave both
        committed probe trees unchanged (for repetition stops, per failing id).
        """
        previous, warned = None, False
        seen_errors = set()
        repetition_commit, previous_repetition = None, {}
        while True:
            if oracle is None:
                oracle = self.run(self.wt, f"harness/oracle-request --area {area}", True)
            if oracle and oracle.get("exit") == 4:
                repetition_stop, errors = self.steps.oracle_refusals(self.wt, oracle)
                if not errors:
                    return oracle
                warning = ""
                if repetition_stop:
                    commit = self.repair_head()
                    if repetition_commit is None or not self.same_repair_trees(area, repetition_commit, commit):
                        previous_repetition = {}
                    repeated = errors.keys() & previous_repetition.keys()
                    if any(previous_repetition[key] for key in repeated):
                        self.stuck(f"oracle refused {area} again, committed probe trees unchanged:\n"
                                   + "\n".join(dict.fromkeys(errors[key] for key in sorted(repeated))))
                    previous_repetition = {key: key in repeated for key in errors}
                    repetition_commit = commit
                    warning = PROBE_REPEAT + "\n" if repeated else ""
                else:
                    repetition_commit, previous_repetition = None, {}
                    repeated = errors.keys() & seen_errors
                    if repeated:
                        self.stuck("The oracle refused a probe again:\n" + "\n".join(
                            dict.fromkeys(errors[key] for key in sorted(repeated))))
                    seen_errors.update(errors)
                self.author(
                    f"The oracle refused {area}. Repair the probe failures below. If the repeated-failure limit stopped "
                    "the run, read its full result, repair build errors in place, and repair or discard crashed probes "
                    "under the usual oracle repair rules. The undecided probes still need to run. Otherwise repair probes marked error:\n"
                    + warning
                    + self.steps.task_input("\n".join(dict.fromkeys(errors.values())),
                                            "oracle probe diagnostics", sealed=True)
                    + f"\nCommit the repairs. The flow will request {area} again.",
                    oracle_repair=True, shared_answer=True)
                self.enter("Oracle")
                oracle = None
                continue
            path = oracle and oracle.get("exit") == 2 and oracle_path(oracle)
            if not path:
                return oracle
            repetition_commit, previous_repetition = None, {}
            commit = self.repair_head()
            if previous:
                unchanged = self.same_repair_trees(area, previous, commit)
                if warned and unchanged:
                    self.stuck(f"oracle refused {area} again, committed probe trees unchanged")
                warned = unchanged
            previous = commit
            self.author(
                f"The oracle refused {area}. Read the full result from the repository root:\n{path}\n{PROBE_REPEAT if warned else ''}\n"
                "If the error points to a declaration report, read it in the item worktree. Resolve conflicting top-level declarations without changing what the probes ask.\n"
                "Repair the probe tree and commit. Never delete a probe by hand. For a case collision, preserve the question and use git mv to give the new probe "
                f"without a golden or passing line a distinct name, updating its function name as needed. The flow will request {area} again.",
                oracle_repair=True)
            self.enter("Oracle")
            oracle = None

    def request_goldens(self, areas, refused=None, *, refresh=()):
        if area_error(areas):
            self.stuck("invalid or duplicate oracle area from the probe author")
        areas = [*areas, *(area for area in refresh if area not in areas)]
        if refused is None:
            self.enter("Oracle")
        paths = []
        for area in areas:
            oracle = self.request_area(area, refused)
            if not oracle:
                self.defect("the oracle run gave no answer")
            if oracle["exit"] == 6:
                self.finish("waiting-for-oracle", "the Mac is unreachable")
            if oracle["exit"] not in (0, 1):
                reason = f"oracle-refused (exit {oracle['exit']}): {utf16_tail(oracle['tail'])}"
                if oracle["exit"] != 2:
                    self.defect(reason)
                self.stuck(reason)
            committed = self.run(self.wt, f"../../harness/commit-goldens {self.milestone} {area}{oracle_record_args(oracle)}")
            if not committed or committed["exit"] != 0:
                tail = utf16_tail(committed["tail"]) if committed else "no answer"
                self.defect(f"the goldens of {area} could not be committed: {tail}")
            self.requested_areas.add(area)
            paths.append(oracle_path(oracle))
        if paths:
            self.oracle_paths = paths

    def goldens_restored(self, areas):
        """Re-record what a rebase after Start restored, with the areas this run already requested."""
        if areas := areas | self.requested_areas:
            self.request_goldens(sorted(areas))
        self.require_goldens(self.check_goldens())

    def covering_probe_error(self, answer, holdouts, before):
        omitted = holdouts.keys() - set(answer.get("areas", []))
        ids = answer.get("coveringProbes", [])
        if not isinstance(ids, list) or any(
                not isinstance(probe, str) or not re.fullmatch(rf"{AREA}/[A-Za-z0-9_]+", probe)
                for probe in ids):
            return "coveringProbes must list full public probe IDs"
        if len(set(ids)) != len(ids) or {probe.rsplit("/", 1)[0] for probe in ids} != omitted:
            return "coveringProbes must list distinct public probe IDs for exactly the omitted landing areas"
        if any(not self.steps.existing_public_probe(self.wt, before, probe) for probe in ids):
            return "coveringProbes must name existing public probes"

    def covering_probe_result(self, probe):
        # Plain JSON report: tools/comparator/README.md, version 1.
        ran = self.run(self.wt, f"tools/conform --no-write --json --filter {probe}", True)
        output = (ran or {}).get("output") or ""
        try:
            report = parse_json(output[output.rfind("\n{") + 1:])
            entry, = report["probes"]
            result = entry["result"]
            if (report["mode"] == "plain" and entry["id"] == probe
                    and result in ("PASS", "FAIL", "TRAP")
                    and report["ok"] is (result == "PASS")
                    and ran["exit"] == (0 if result == "PASS" else 1)):
                return result, output
        except (AttributeError, KeyError, TypeError, ValueError, RecursionError):
            pass
        self.defect(f"tools/conform gave no valid covering-probe verdict for {probe} (exit {(ran or {}).get('exit')})")

    def remember_landing_probes(self, before, area):
        added = self.steps.public_probe_additions(self.wt, before, area)
        self.landing_probes.update(added)
        return added

    def landing_probe_repair(self, patch):
        failures = []
        for probe in sorted(self.landing_probes):
            result, output = self.covering_probe_result(probe)
            if result != "PASS":
                failures.append((probe, result, output))
        if failures:
            task = "Repair the failing public landing repair probes and commit. The judge printed:\n"
            task += self.steps.task_input("\n".join(output for _, _, output in failures),
                                          "public landing probe diagnostics")
            state = self.landing_probe_failures.record((patch, probe, result) for probe, result, _ in failures)
            if state == "stuck":
                self.stuck("public landing repair probes still fail", failure=task)
            return task + ("\n" + REPEAT if state == "warn" else "")

    def land_over_listed(self, units):
        """Count a landing to be repeated because only cases listed as flaky failed it."""
        self.listed_landings += 1
        if self.listed_landings > LISTED_RELANDINGS:
            self.planner.update(item=self.item, failures=dict(main=[], varying=[], listed=units))
            self.finish("blocked", "only tests listed as flaky on main still fail after "
                        f"{LISTED_RELANDINGS} more landings")

    def holdout_returned(self, keys):
        for _, area in keys:
            self.stuck(f"holdout landing failure returned after its owner answered in {area}")

    def land_over_repaired(self, varying, repaired, listed):
        """Count a landing to be repeated on the new main because nothing that failed is left for
        the item or still fails on main."""
        self.listed_landings = 0
        self.repaired_landings += 1
        if self.repaired_landings > REPAIRED_RELANDINGS:
            self.planner.update(item=self.item, failures=dict(main=[], varying=varying, repaired=repaired,
                                                              **({"listed": listed} if listed else {})))
            self.finish("blocked", "only failures that main has repaired since still fail after "
                        f"{REPAIRED_RELANDINGS} more landings")

    def listed_now(self, output, origin):
        """The failed landing's origin, less the item units that main has listed since."""
        answer = self.land_answer(".", f"NASHI_CHECK_OUTPUT={quote(str(output))} "
                                  f"harness/failure-origin --listed {self.item}")
        units = answer and answer.get("listed")
        if not isinstance(units, list) or not all(
                isinstance(unit, list) and all(isinstance(s, str) for s in unit) for unit in units):
            self.defect("harness/failure-origin gave no valid list of the flaky units")
        found = [unit for unit in origin["item"] if unit in units]
        if not found:
            return origin
        return dict(origin, item=[unit for unit in origin["item"] if unit not in units],
                    listed=origin.get("listed", []) + found)

    def landing_command(self, option=""):
        command = f"harness/land {self.item}{option}"
        notes = {point: decision["file"] for point, decision in self.unmet_points.items()
                 if decision.get("verdict") == "open"}
        if notes:
            command += " --unmet-notes " + quote(compact(notes))
        if self.kind in ("app", "fuzz"):
            match = re.search(r"`([^`]+)`", self.goal)
            if not match:
                self.stuck("the goal of a fuzz or app item must name its command between backquotes")
            check = match[1]
            if self.kind == "fuzz":
                check = "export NASHI_FUZZ_RECHECK_DIFFS=1 && " + check
            command += " --command " + quote(check)
        return command

    def landing_repair(self, patch, *, may_continue=True):
        if patch in self.failed_landings:
            output, origin, reports, overfits = self.failed_landings[patch]
            origin = self.listed_now(output, origin)
            if not origin["item"]:
                del self.failed_landings[patch]
                self.returned_landings.discard(patch)
                if may_continue and patch in self.continuable and not (
                        origin["main"] or origin["varying"] or origin.get("repaired")):
                    self.continued = origin["listed"]
                else:
                    self.land_over_listed(origin["listed"])
                return self.landing_probe_task(patch)
            if patch in self.returned_landings:
                self.stuck("the landing repair returned the same failed patch-id again",
                           failure=self.landing_repair_prompt(output, origin, origin["item"], replay=True))
            self.returned_landings.add(patch)
            return self.repair_landing(output, origin, reports, replay=True, overfits=overfits)
        return self.landing_probe_task(patch)

    def landing_probe_task(self, patch):
        if task := self.landing_probe_repair(patch):
            self.last_judge = task
            return task, []

    def repair_holdout_coverage(self, holdouts, before, authored, areas, task):
        summary = authored["summary"]
        failed = {}
        named = authored.get("coveringProbes", [])
        self.landing_probes.update(named)
        for probe in named:
            result, _ = self.covering_probe_result(probe)
            if result != "PASS":
                failed[probe] = result
        retry = holdouts.keys() - set(areas) - {probe.rsplit("/", 1)[0] for probe in failed}
        for area in sorted(holdouts.keys() & set(areas)):
            if not self.remember_landing_probes(before, area):
                self.stuck(f"holdout landing repair: no new public probe was committed for {area}")
        if retry:
            retry_before = self.steps.branch_tip(self.wt)
            repaired = self.author(
                "The judge passed every covering public probe you named for the areas below. "
                "The landing judge shows the behavior is still uncovered. Commit a new public probe "
                "for each listed area, include the areas in your answer, and return an empty coveringProbes array. "
                "Keep sealed probe "
                "identifiers, paths, source, and values out of the answer and public files.\n"
                + compact({area: holdouts[area][0] for area in sorted(retry)}),
                sealed=True)
            for area in sorted(retry):
                if not self.remember_landing_probes(retry_before, area):
                    self.stuck(f"holdout landing repair: no new public probe was committed for {area}")
                if area not in areas:
                    areas.append(area)
            areas.extend(area for area in repaired.get("areas", []) if area not in areas)
            summary += " " + repaired["summary"]

        for probe, result in failed.items():
            task = (task + "\n" if task else "") + (
                f"Required landing repair: public probe {probe} returned {result} on the item branch. "
                "Repair the behavior it demonstrates. This behavior previously passed and is protected "
                "by the passing-probe ratchet (§2.3.4), including when the item goal allows other "
                "public probes to remain failing.")
        new_areas = sorted(holdouts.keys() & set(areas))
        if new_areas:
            task = (task + "\n" if task else "") + (
                f"Repair the behavior demonstrated by the new public probes in {', '.join(new_areas)}.")
        return task, summary

    def probes(self, findings, task=None, *, warn=False, given=None, landing=False,
               earlier=(), refresh=(), holdouts=None, review_holdouts=(), judged=0):
        """Hand `findings` to the probe author. The first `judged` are check failures, not findings."""
        # Give each extra round its own answer and oracle areas so another finding's
        # recording cannot turn a refusal into a successful repair.
        rounds = [finding for finding in findings if isinstance(finding, NarrowerFinding)]
        if rounds and len(findings) > 1:
            ordinary = [finding for finding in findings if not isinstance(finding, NarrowerFinding)]
            if ordinary:
                task = self.probes(ordinary, task, warn=warn, given=given, landing=landing,
                                   earlier=earlier, refresh=refresh, holdouts=holdouts, judged=judged)
            for finding in rounds:
                task = self.probes([finding], task, warn=warn, given=given, landing=landing, earlier=earlier)
            return task
        warning = "\n" + REPEAT if warn else ""
        first = self.next_probe_number
        self.next_probe_number += len(findings)
        current = {number: finding if isinstance(finding, str) else compact(finding)
                   for number, finding in enumerate(findings, first)}
        narrower = {number: finding for number, finding in current.items()
                    if isinstance(finding, NarrowerFinding)}
        for finding in narrower.values():
            root = self.probe_recordings[finding.number]["root"]
            if root in self.narrower_used:
                self.record_dispute(finding.number, finding, finding.explanation)
                return task
            self.narrower_used.add(root)
        if narrower:
            self.remember_probe_recordings()
        # A closed set bounds findings; a check failure may still need a probe added.
        bound = list(current)[judged:] if self.probes_closed() else []
        verbs = "repair or say why not" if bound and not judged else "repair, add, or say why not"
        payload = self.steps.task_input(compact(findings), "current probe findings", sealed=True)
        prompt = (f"Answer these findings in the probes or the spec memo of the item ({verbs}), and commit. "
                               "Return every Module/Area needing an oracle request in areas.\n"
                               + payload + f"\nCurrent finding numbers in order: {compact(list(current))}." + warning)
        if bound:
            if judged:
                prompt += (f"\nThe bound below holds for the findings numbered {compact(bound)}. "
                           "The other entries are check failures, which it does not cover.")
            prompt += CLOSED_SET + self.probe_count_words()
        elif narrower or any(isinstance(finding, ReopenedFinding) for finding in current.values()):
            prompt += self.probe_count_words()
        prompt += DECLINED_WORDS
        for number, finding in narrower.items():
            previous = self.probe_answers[finding.number]
            prompt += ("\nThis is the one additional round after a new golden. Within the goal's probe count, "
                       "change or add a probe and request its area, or explain why no probe can show the "
                       "behavior or why the count is used up.\n"
                       + self.steps.task_input(
                           f"Current finding {number}: {finding}\n"
                           + (f"Implementer's reason: {finding.explanation}\n" if finding.explanation else "")
                           + f"Earlier finding {finding.number}: {previous}",
                           "finding raised after new goldens", sealed=True))
        withheld = {number: finding.identity for number, finding in current.items()
                    if isinstance(finding, WithheldFinding)}
        if withheld:
            prompt += ("\nMatch these current finding numbers to the labels of the withheld implementer findings below.\n"
                       + self.steps.task_input(compact(withheld), "withheld finding labels", sealed=True))
        coverage_error = None
        if holdouts:
            before = self.steps.branch_tip(self.wt)
            prompt += ("\nFor each area below, read its sealed landing report in the item worktree. "
                       "Write new public probes observing the same member with the same kind of input. "
                       "Keep sealed probe identifiers, paths, source, and values out of the answer "
                       "and public files. Commit the new public probes and return their areas. If "
                       "existing public probes already cover the behavior in an area, omit that area "
                       "from areas and list the full Module/Area/name IDs of its covering public "
                       "probes in coveringProbes. Use an empty coveringProbes array if no area is omitted.\n"
                       + self.steps.task_input(compact({area: path for area, (path, _) in holdouts.items()}),
                                               "sealed landing report paths", sealed=True))

            def coverage_error(answer):
                return self.covering_probe_error(answer, holdouts, before)

        prior_tip = self.steps.branch_tip(self.wt) if given is not None else None
        before_review = self.steps.review_state(self.wt) if review_holdouts else None
        if review_holdouts:
            prompt += "\nDescribe your answer by area. The flow withholds any answer that names a holdout probe."
        authored = self.author(self.steps.task_history(prompt, "Earlier landing repairs:", earlier),
                               shared_answer=given is not None, sealed=bool(holdouts),
                               coverage_error=coverage_error, current=current, review_holdouts=bool(review_holdouts))
        texts = dict.fromkeys(current, (self.handed_goal, self.handed_adrs))

        def disputable(number, match):
            """Whether the author's match of `current[match]` with `number` would make a dispute."""
            if match not in current:
                return False
            if given and number in given:
                return True
            # A review finding the author answered before comes back too; one that names a holdout probe
            # is handled as any other finding.
            return (given is None and not landing and self.probes_closed() and number in self.probe_answers
                    and not self.steps.names_holdout(
                        self.wt, current[match] + "\n" + self.probe_answers[number].summary))

        authored, renewed = self.ask_reopened(
            authored, current,
            dict(shared_answer=given is not None, sealed=bool(holdouts), review_holdouts=bool(review_holdouts)))
        texts.update(renewed)
        if self.review_pending and given is None and not landing:
            self.record_review_answer("Probe author", authored)
            if review_holdouts and before_review[1:] == self.steps.review_state(self.wt)[1:]:
                self.review_exchange.append("Holdout findings unanswered: " +
                                            ", ".join(str(i + 1) for i in review_holdouts))
        disputed = False
        followups = []
        repeated_by_author = set()
        for number, match in zip(authored.pop(ALREADY_ANSWERED, []),
                                 authored.pop(ALREADY_ANSWERED_CURRENT, [])):
            if not disputable(number, match):
                # Its texts are unchanged; the refusal goes on to the number that brought it back.
                if (number in self.declined and match in current
                        and not isinstance(current[match], WithheldFinding)
                        and not self.steps.names_holdout(self.wt, current[match])):
                    self.declined[match] = self.declined[number]
                continue
            if match in narrower:
                repeated_by_author.add(match)
                continue
            if given and number in given:
                finding = current.pop(match)
                if repeat := self.narrower_finding(number, finding):
                    followups.append(repeat)
                else:
                    self.record_dispute(number, finding)
                    disputed = True
            else:
                reason = (f"answered probe finding raised again: {current.pop(match)}\n"
                          f"Probe author's answer:\n{self.probe_answers[number].summary}")
                self.class_as_gaps({number: reason}, {number: ""},
                                   {number: (reason, "answered review finding raised again")})
                finding = findings[match - first]
                self.gapped.add(finding.problem if isinstance(finding, ReopenedFinding) else finding["problem"])
                disputed = True
        if unmet := authored.get("unmet"):
            for finding in narrower.values():
                self.record_dispute(finding.number, finding, finding.explanation, followup=authored["summary"])
            self.stuck(unmet)
        areas = list(authored.get("areas", []))
        if (disputed and not (current or followups or areas or task or holdouts or refresh or authored.get("open"))
                and prior_tip == self.steps.branch_tip(self.wt) and not self.probes_closed()):
            self.stuck("")
        summary = authored["summary"]
        if holdouts:
            task, summary = self.repair_holdout_coverage(holdouts, before, authored, areas, task)
        refusals = authored.pop(DECLINED_FOR_COUNT, [])
        refused_numbers = {entry["number"] for entry in refusals}
        for declined in refusals:
            number = declined["number"]
            if (number in current and not isinstance(current[number], WithheldFinding)
                    and not self.steps.names_holdout(self.wt, current[number] + "\n" + authored["summary"])):
                if refusal := self.declined.get(number):
                    # Handed on by this answer: the numbers of one refusal stay one.
                    refusal.probes, (refusal.goal, refusal.adrs) = declined["probes"], texts[number]
                else:
                    self.declined[number] = Refusal(declined["probes"], *texts[number])
        changed_areas = self.steps.changed_probe_areas(self.wt, prior_tip, areas) if given is not None and areas else []
        for number, finding in narrower.items():
            if (not changed_areas or number in repeated_by_author
                    or number in refused_numbers):
                disputed = True
                self.record_dispute(finding.number, finding, finding.explanation,
                                    followup=authored["summary"])
                current.pop(number, None)
                self.declined.pop(number, None)
        if (narrower and disputed and not (current or areas or task or authored.get("open"))
                and prior_tip == self.steps.branch_tip(self.wt) and not self.probes_closed()):
            self.stuck("")
        answer = work_answer_text(authored)
        tip = self.steps.branch_tip(self.wt) if areas else None
        for number, finding in current.items():
            summary = authored["summary"]
            if number in narrower:
                previous = self.probe_answers[finding.number]
                summary = f"{previous.summary}\nProbe author's additional answer:\n{summary}"
                previous.summary = summary
            self.probe_answers[number] = ProbeExchange(str(finding) if number in narrower else finding,
                                                       answer, summary)
            if changed_areas and number not in refused_numbers and not isinstance(finding, WithheldFinding):
                prior = self.probe_recordings.get(finding.number) if number in narrower else None
                self.probe_recordings[number] = dict(root=prior["root"] if prior else number,
                                                     tip=tip, areas=changed_areas, recorded=False)
            # Findings routed directly to the author can include protected review text.
            if given is not None:
                self.work_probe_numbers.add(number)
        if landing:
            self.completed("Spec and probes")
        if self.probe_recordings:
            self.remember_probe_recordings()
        self.request_goldens(areas, refresh=refresh)
        recorded = bool(changed_areas and self.steps.new_probe_goldens(self.wt, tip, changed_areas))
        for number in current.keys() & self.probe_recordings.keys():
            self.probe_recordings[number]["recorded"] = recorded
        if self.probe_recordings:
            self.remember_probe_recordings()
        if followups:
            return self.probes(followups, task, given=given, landing=landing, earlier=earlier)
        self.require_goldens(self.check_goldens())
        if landing:
            self.completed("Oracle")
            summary = self.repair_summary("Probe author's repair", summary)
            self.landing_summaries = [*earlier, summary]
        if self.args.get("baseline"):
            return task
        # A mixed review needs one implementation after probe repairs.
        task = (task + "\n" if task else "") + (
            "Implement the behavior required by the item goal, bring the memo in line, and commit.")
        return self.steps.task_history(task, "Earlier landing repairs:", self.landing_summaries) if landing else task

    def start(self):
        match = re.search(r"`([^`]+)`", self.goal)
        if self.kind == "fuzz" and match and re.search(r"(?<![\w-])--record-only(?![\w-])", match[1]):
            self.stuck("--record-only is no longer supported by fuzz items")
        self.resume = self.args.get("resume", "Oracle")
        restored_areas = self.args.get("restored_areas", [])
        if self.args.get("started"):
            self.restore_disputes()
            self.restore_probe_recordings()
        else:
            behind = self.start_worktree()
            self.restore_disputes()
            self.restore_probe_recordings()
            if behind:
                restored_areas = self.start_rebase()
            self.resume = self.resume_from()
            if self.resume != "Work":
                return
            # The kind of the first Work step: an app or fuzz item runs its command first, which
            # builds as every run that judges does.
            build = "make build" if self.kind in ("fuzz", "app") else WORK_BUILD
            if not self.run(self.wt, build):
                self.defect("the first build gave no answer")

        initial, refused = self.args.get("initial"), self.args.get("refused")
        if self.resume == "Oracle" or not self.args.get("started"):
            if refused:
                self.request_goldens([self.item], refused)
            if restored_areas:
                self.request_goldens(sorted(restored_areas))
            self.require_goldens(initial.get("check") if initial and not restored_areas else self.check_goldens())
            if self.resume == "Oracle":
                self.completed("Oracle")
        if self.resume in ("Review", "Land"):
            return

        if self.kind in ("fuzz", "app"):
            self.enter("Work")
            if not match:
                self.stuck("the goal of a fuzz or app item must name its command between backquotes")
            ran = self.run(self.wt, match[1], capture=self.kind == "fuzz")
            if not ran:
                self.defect("the run gave no answer")
            self.planner = dict(item=self.item, exit=ran["exit"], result=ran.get("json") or utf16_tail(ran["tail"], 1500))
            if self.kind == "fuzz":
                return self.fuzz_work(ran)
            if ran["exit"] != 0:
                return self.command_repair_task()
            if not self.steps.branch_changes(self.wt, []) and not self.steps.behind_main(self.wt):
                self.finish_clean_command("the app command passed")
        elif not self.args.get("baseline"):
            return "Do the item: implement it in the item worktree and commit."

    def command_repair_task(self):
        detail = self.steps.task_input(str(self.planner["result"]), "command failure")
        return ("Repair the command failure in the item worktree and commit. "
                f"The command exited {self.planner['exit']}:\n{detail}")

    def fuzz_status(self, ran, command, accepted, *, oracle=False):
        if ran and ran["exit"] in accepted:
            return
        if oracle and ran and ran["exit"] == 6:
            self.finish("waiting-for-oracle", f"{command} is waiting for the oracle")
        detail = f"exit {ran['exit']}: {utf16_tail(ran['tail'])}" if ran else "no answer"
        self.defect(f"{command} failed: {detail}")

    def fuzz_work(self, ran):
        self.fuzz_status(ran, "the fuzz command", (0, 1), oracle=True)
        report = fuzz_report(ran)
        if report is None and "fuzz" not in self.planner and not any(
                line.startswith("{") for line in ran.get("output", "").splitlines()):
            # A command without a differential fuzz report follows ordinary command repair.
            return self.command_repair_task() if ran["exit"] else None
        if report is None:
            self.defect("the fuzz command did not give a valid summary")
        module, cases, diffs, paths = (report.get(key) for key in ("module", "cases", "diffs", "diff_files"))
        if ("record_only" in report
                or not isinstance(module, str) or not re.fullmatch(FUZZ_MODULE, module)
                or type(cases) is not int or type(diffs) is not int or not 0 <= diffs <= cases
                or bool(diffs) != (ran["exit"] == 1)
                or not isinstance(paths, list) or len(paths) != diffs or not all(map(diff_path, paths))
                or len(set(paths)) != diffs):
            self.defect("the fuzz command gave an inconsistent summary")
        previous = self.planner.get("fuzz")
        if previous and (module, cases) != (previous["module"], previous["cases"]):
            self.defect("the repeated fuzz command changed its module or case count")
        stats = self.planner["fuzz"] = dict(module=module, cases=cases, diffs=diffs, minimized=0, passed=None)
        if not diffs:
            if not self.steps.branch_changes(self.wt, []) and not self.steps.behind_main(self.wt):
                self.finish_clean_command("the fuzz run found zero diffs")
            return None
        regressions = []
        for path in paths:
            minimized = self.minimize_fuzz_diff(module, path)
            if minimized is None:
                continue
            if minimized in regressions:
                self.defect(f"the minimizer reported the same regression twice: {minimized}")
            regressions.append(minimized)
            stats["minimized"] = len(regressions)
            if len(regressions) == FUZZ_LIMIT:
                break
        if regressions:
            self.commit_fuzz_regressions(regressions)
            self.regression_failures = History()
            self.stale_fuzz_runs = History()
            return self.fuzz_repair_task(module, "Repair these committed cases:\n" + "\n".join(regressions))
        if self.stale_fuzz_runs.record([(path,) for path in paths]) == "stuck":
            if not self.steps.branch_changes(self.wt, []):
                self.stuck("the fuzz command keeps reporting diffs that no longer differ in the minimizer")
            # The recorded regressions pass. Let landing judge the committed work and
            # make its final command verdict, even if the remaining diffs are stale.
            self.planner.pop("fuzz")

    def finish_clean_command(self, reason):
        if self.resume == "Work":
            self.completed("Work")
        abandoned = self.run(".", f"harness/item abandon {self.item}")
        if not abandoned or abandoned["exit"] != 0:
            self.defect("could not remove the clean command item's worktree and branch")
        self.finish("landed", reason)

    def minimize_fuzz_diff(self, module, path):
        command = f"fuzz/minimize/minimize --module {module} -- {quote(path)}"
        ran = self.run(self.wt, command, True)
        self.fuzz_status(ran, command, (0,), oracle=True)
        report = fuzz_report(ran) or {}
        written, stale = report.get("regressions"), report.get("not_differing")
        if report.get("module") == module and isinstance(written, list) and isinstance(stale, list):
            if len(written) == 1 and not stale and isinstance(written[0], str) and re.fullmatch(
                    rf"conformance/regressions/{module}/{FUZZ_REGRESSION_CASE}\.json", written[0]):
                return written[0]
            if not written and len(stale) == 1 and isinstance(stale[0], str) and re.fullmatch(FUZZ_CASE, stale[0]):
                return None
        self.defect(f"the minimizer gave an invalid result for {path}")

    def commit_fuzz_regressions(self, paths):
        files = " ".join(map(quote, paths))
        subject = quote(f"[M{self.milestone}][fuzz] Record minimized regression cases")
        body = quote("Record the simulator results for the sampled differences before repairing them.")
        # A kept branch may already contain identical cases from an earlier Work attempt.
        command = (f"git add -- {files} && "
                   f"{{ git diff --cached --quiet -- {files}; code=$?; "
                   f'if [[ "$code" == 1 ]]; then git commit -m {subject} -m {body} -- {files}; '
                   'else exit "$code"; fi; }')
        ran = self.run(self.wt, command)
        if not ran or ran["exit"] != 0:
            detail = utf16_tail(ran["tail"]) if ran else "no answer"
            self.defect(f"could not commit the minimized regression cases: {detail}")

    def fuzz_repair_task(self, module, detail):
        return ("Repair the framework behavior under Sources/ and commit. "
                "The flow has recorded the simulator results as regression cases. "
                f"Run `tools/conform --regressions --modules {module}` to verify the repair.\n"
                + self.steps.task_input(detail, "fuzz regression diagnostics"))

    def check_fuzz_regressions(self):
        stats = self.planner.get("fuzz")
        if not stats:
            return None
        while True:
            if stats["diffs"]:
                if task := self.judge_fuzz_regressions(stats):
                    return task
            command = re.search(r"`([^`]+)`", self.goal)[1]
            ran = self.run(self.wt, "export NASHI_FUZZ_RECHECK_DIFFS=1 && " + command, capture=True)
            self.fuzz_status(ran, "the fuzz command", (0, 1), oracle=True)
            self.planner.update(exit=ran["exit"], result=ran.get("json") or utf16_tail(ran["tail"], 1500))
            if task := self.fuzz_work(ran):
                return task
            stats = self.planner.get("fuzz")
            if not stats or not stats["diffs"]:
                return None

    def judge_fuzz_regressions(self, stats):
        module = stats["module"]
        command = f"tools/conform --regressions --modules {module}"
        ran = self.run(self.wt, command)
        self.fuzz_status(ran, command, (0, 1))
        stats["passed"] = ran["exit"] == 0
        if stats["passed"]:
            return None
        failure = utf16_tail(ran["tail"])
        state = self.regression_failures.record([(failure,)])
        if state == "stuck":
            self.stuck(f"{command} keeps failing:\n{failure}")
        warning = f"\n{REPEAT}" if state == "warn" else ""
        return self.fuzz_repair_task(module, f"{command} failed:\n{failure}{warning}")

    def review_check(self, command, prefix, *, recovery=None):
        """Read the checker result, collecting fingerprints from a recoverable mismatch."""
        ran = self.run(self.wt, command)
        if not ran:
            self.defect(prefix + "the runner gave no answer")
        status = ran["exit"]
        if recovery is not None and status in (FINDINGS_REFUSED, FINDINGS_DIFFER, FINDINGS_MISSING):
            diagnostic = ran["tail"].rstrip().rsplit("\n", 1)[-1]
            if not diagnostic.startswith("findings-holdout: "):
                self.defect(prefix + "missing findings file diagnostic")
            if status == FINDINGS_REFUSED:
                return diagnostic
            if status == FINDINGS_DIFFER:
                fingerprints = (parsed(ran) or {}).get("fingerprints")
                if not isinstance(fingerprints, list) or not all(
                        isinstance(value, str) and re.fullmatch(r"[0-9a-f]{64}", value)
                        for value in fingerprints) or fingerprints != sorted(set(fingerprints)):
                    self.defect(prefix + "invalid fingerprints from the mismatched findings file")
                recovery.update(fingerprints)
            return FindingsRetry(diagnostic, prefix + f"exit {status}: {diagnostic}")
        if ran["exit"] != 0:
            self.defect(prefix + f"exit {ran['exit']}: {utf16_tail(ran['tail'])}")
        return parsed(ran) or {}

    def naming_holdout(self, findings, recovery):
        """The indexes of the findings that name a holdout probe, or why the findings file is refused."""
        # harness/review-findings.md, version 5. Only the digest goes on the command line.
        expected = digest(canonical(findings))
        answer = self.review_check(f"../../harness/findings-holdout {expected}", FINDINGS_CHECK_FAILURE,
                                   recovery=recovery)
        if isinstance(answer, (str, FindingsRetry)):
            return answer
        held = answer.get("holdout")
        if (type(answer.get("count")) is int and answer["count"] == len(findings)
                and answer.get("digest") == expected and isinstance(held, list)
                and all(type(i) is int and 0 <= i < len(findings) for i in held)):
            return set(held)
        self.defect(FINDINGS_CHECK_FAILURE +
                    "exit 0 with an answer whose count, indexes or digest are not those of the findings given")

    def carrier_findings(self, probes, held):
        """ADR-0055 (b) 2. Report unlisted areas to the planner, redacting held findings."""
        prefix = "the check of the branch for a carrier's probe findings gave no valid answer: "
        state = self.review_check("../../harness/carrier-areas", prefix)
        listed = state.get("listed")
        if type(state.get("sources")) is not bool or not isinstance(listed, list) or not all(isinstance(a, str) for a in listed):
            self.defect(prefix + "exit 0 with an answer that is not {sources, listed}")
        remaining, told = [], []
        for i, finding in probes:
            match = AREA_OF_FILE.search(finding.get("file", ""))
            area = (match[1] or match[2]) if match else None
            if state["sources"] and finding.get("where") == "probe" and area and area not in listed:
                if i in held:
                    told.append(dict(area=area, namesHoldoutProbe=True))
                    remaining.append((i, finding))
                else:
                    told.append(dict(area=area, **{k: finding[k] for k in ("file", "line", "problem") if k in finding}))
            else:
                remaining.append((i, finding))
        if told:
            self.planner.setdefault("probeFindings", []).extend(told)
            self.planner.update(item=self.item, note="review findings in probes of areas not in conformance/TARGET_AREAS.txt, "
                                "which this item changing Sources/ may not answer (ADR-0055 (b) 2); queue a baseline item of each area")
        return remaining

    def record_gaps(self, findings):
        expected = digest(canonical(findings))
        prefix = "the record of the review findings in the gaps files gave no valid answer: "
        answer = self.review_check(f"../../harness/findings-holdout {expected} --record-gaps {self.milestone}", prefix)
        if answer.get("digest") != expected or not isinstance(answer.get("paths"), list):
            self.defect(prefix + "exit 0 with an answer whose digest or paths are not those of the findings given")

    def review(self):
        self.enter("Review")
        state = self.steps.review_state(self.wt)
        self.reviews += 1
        self.review_round = self.steps.review_rounds(self.item) + 1
        closed = self.probes_closed()
        counts = self.probe_count_words() if closed else ""
        self.keep_disputes()
        file = f"{self.wt}/conformance/holdout/.review-findings.json"
        task = (f"Review the item's diff. Before you answer, write the findings of your answer to {file}, "
                "below the repository root, with the Write tool, as harness/review-findings.md states.")
        task = self.steps.task_history(task, "Earlier landing repairs:", self.landing_summaries)
        rules = ("\nWhen a Goal unmet: finding from the preceding review still applies, reuse its exact "
                 "problem text so the flow can recognize the repeated goal point.")
        if self.open_points:
            rules = self.with_open_points(rules)
            rules += ("\nDefer an open point whose only remaining requirement is verification by the landing judges. "
                      "The judges run after review. Report any concrete gap the available evidence shows in the branch "
                      "as a must-fix Goal unmet: finding.")
        rules += (f"\nKind of the item: {self.kind}. Review round: {self.review_round}. "
                  f"Its probe set is {'closed' if closed else 'open'} (PROMPT.md §7.6, Bound of the review)."
                  + counts)
        reopenable = frozenset(number for number in self.declined if self.changed_texts(number))
        if reopenable:
            rules += ("\nThese probe findings were declined only for want of an allowance of new probes, and since "
                      "then the goal or an ADR it cites changed on main. A finding of yours that raises one of them "
                      "again holds its number in `declined`, is mustFix and holds no `gaps`.")
            rules = self.steps.task_history(rules, "Reopenable declined probe findings:", (
                f"Probe finding {number}: {self.probe_answers[number].finding}" for number in sorted(reopenable)),
                sealed=True)
        unmet = dict(enumerate(self.unmet_points, 1))
        decisions = {number: self.unmet_points[point] for number, point in unmet.items()}
        if unmet:
            points = compact([dict(number=number, point=point, **decisions[number])
                              for number, point in unmet.items()])
            rules += ("\nImplementer's unmet points (ADR-0404):\n"
                + self.steps.task_input(points, "implementer unmet points")
                + "\nReturn an unmetVerdicts entry for every point without a verdict. "
                  "For a point with a holds verdict, return holds again if it still blocks the goal, "
                  "or open if it now qualifies. Omit it if repaired. Keep earlier open verdicts in view. "
                  "Give the reason and, for open, the documentation path where the point belongs. "
                  "For holds, set `repairable` to true if the implementer can still reach the point in this run "
                  "with the recordings, probes and files it has, and say in the reason what to do next. "
                  "The flow creates the corresponding repair requests.")
        rules += f"\nGoal of the item: {self.goal}\nITEM: {self.item}"
        # The reviewer reads the whole diff, so the oldest exchanges can go when the task would be too long.
        history = ["\n".join(exchange) for exchange in self.review_history]
        while True:
            omitted = len(self.review_history) - len(history)
            heading = "Earlier reviews and owner answers" + (f" (the oldest {omitted} left out)" if omitted else "") + ":"
            whole = with_history(task, heading, history) + rules
            if len(history) <= 1 or len(whole.encode("utf-8")) <= TASK_LIMIT_BYTES:
                break
            del history[0]
        if history:
            bounded = [self.steps.task_input(entry, "earlier review and owner answers", sealed=True)
                       for entry in history]
            whole = with_history(task, heading, bounded) + rules
        held = set()
        pending = set()
        reconciling = False

        def answer_error(answer):
            if reason := review_error(answer):
                return reason
            if reason := unmet_verdict_error(answer, decisions):
                return reason
            if answer.get("unmetVerdicts") and self.steps.names_holdout(self.wt, compact(answer["unmetVerdicts"])):
                return HoldoutAnswer("the reviewer's unmet verdicts name a holdout probe")
            for index, finding in enumerate(answer["findings"]):
                if "declined" in finding and (finding["declined"] not in reopenable or not finding["mustFix"]
                                              or "gaps" in finding):
                    return (f"findings[{index}].declined must be one of {compact(sorted(reopenable))}, on a mustFix "
                            "finding without gaps")

        def validate(answer):
            nonlocal held, reconciling
            findings = answer.get("findings") if isinstance(answer, dict) else None
            objects = [value for value in findings if isinstance(value, dict)] if isinstance(findings, list) else []
            current = {self.steps.finding_fingerprint(finding) for finding in objects}
            reason = answer_error(answer)
            if reason and not reconciling:
                pending.update(current)
                return reason
            checked = self.naming_holdout(objects, pending)
            if isinstance(checked, FindingsRetry):
                reconciling = True
                pending.update(current)
                return checked
            if reason or isinstance(checked, str):
                pending.update(current)
                return reason or checked
            if reconciling:
                withdrawals = answer.get("withdrawals", [])
                withdrawn = set()
                if isinstance(withdrawals, list):
                    for withdrawal in withdrawals:
                        if not isinstance(withdrawal, dict):
                            continue
                        finding = withdrawal.get("finding")
                        explanation = withdrawal.get("reason")
                        if (isinstance(finding, dict) and isinstance(explanation, str)
                                and explanation.strip() and len(explanation.splitlines()) == 1):
                            withdrawn.add(self.steps.finding_fingerprint(finding))
                if pending - current - withdrawn:
                    pending.update(current)
                    diagnostic = "an earlier finding was omitted without an explained withdrawal"
                    return FindingsRetry(diagnostic, FINDINGS_CHECK_FAILURE + diagnostic)
            held = checked

        review = self.steps.agent("nashi-reviewer", whole,
                                  self.phase, f"review {self.reviews}: {self.item}", REVIEW, validate=validate,
                                  fresh_task=whole)
        findings = review["findings"]
        self.review_pending = False
        self.review_holdouts = ()
        self.steps.count_review(self.item)
        # In a closed set a finding that names a gaps file is recorded there and goes to no owner.
        barred = {i for i, f in enumerate(findings) if closed and "gaps" in f}
        must = [(i, f) for i, f in enumerate(findings) if f.get("mustFix") and i not in barred]
        if barred:
            self.record_gaps(findings)
        earlier = self.review_exchange
        # A normal goal finding can also identify an earlier held point.
        for index, finding in must:
            if index not in held and finding["problem"].startswith("Goal unmet: "):
                point = finding["problem"].removeprefix("Goal unmet: ")
                if self.unmet_points.get(point, {}).get("verdict") == "holds" and not self.repairs_go_on(point, state):
                    self.repeated_unmet(point, finding["problem"])
        verdict_work = self.apply_unmet_verdicts(unmet, review.get("unmetVerdicts", []), state)
        if state == self.reviewed_state and verdict_work and verdict_work == self.previous_verdict_work:
            self.stuck("The unmet-review repair left the tree unchanged.\n" + compact(verdict_work))
        self.previous_verdict_work = verdict_work
        unchanged = self.record_review(state, findings, held, must)
        if barred:
            # The unchanged-tree check compares what the owners changed, not this record.
            self.reviewed_state = self.steps.review_state(self.wt)
        goal_findings = {f["problem"] for i, f in must if i not in held and f.get("where") == "other"
                         and f["problem"].startswith("Goal unmet: ")}
        raised = [(i, f) for i, f in must if "declined" in f and i not in held]
        self.gapped -= {f["problem"] for _, f in raised}
        must = self.class_returned([pair for pair in must if pair not in raised], held, earlier, unchanged)
        if not must and not raised and not verdict_work:
            self.previous_goal_findings = set()
            self.last_review = compact([])
            return None, []
        # Keep indexes in the complete review, including findings that need no repair.
        probes = [(i, f) for i, f in must if f.get("where") == "probe" or i in held] + raised
        code = [f for i, f in must if f.get("where") != "probe" and i not in held] + verdict_work
        self.last_review = compact(code)
        self.previous_goal_findings = goal_findings - self.gapped
        if self.kind == "fix" and any(f.get("where") == "probe" for _, f in probes):
            probes = self.carrier_findings(probes, held)
        probes = self.reopen_reviewed(probes, raised)
        self.review_holdouts = tuple(i for i, _ in probes if i in held)
        task = None
        if code:
            task = ("Apply these must-fix review findings and commit. Report under probeFindings any you cannot settle without changing a probe.\n"
                    + self.steps.task_input(self.last_review, "must-fix review findings"))
        self.review_pending = bool(task or probes)
        return task, [f for _, f in probes]

    def repeated_unmet(self, point, current):
        reason = f"Goal unmet: {point}\nEarlier reviewer verdict: {self.unmet_points[point]['reason']}\n{current}"
        self.end_review(reason, f"Goal unmet: {point}")

    def repairs_go_on(self, point, state):
        """Whether a held point may come back once more: its last repair changed the tree, and rounds are left."""
        return (self.unmet_points[point].get("repairable") is True and state != self.reviewed_state
                and self.unmet_repairs.get(point, 0) < UNMET_REPAIR_LIMIT)

    def apply_unmet_verdicts(self, points, verdicts, state):
        findings = []
        for entry in verdicts:
            point = points[entry["number"]]
            decision = {key: value for key, value in entry.items() if key != "number"}
            if decision["verdict"] == "holds":
                if self.unmet_points[point].get("verdict") == "holds" and not (
                        decision.get("repairable") and self.repairs_go_on(point, state)):
                    self.repeated_unmet(point, f"Reviewer again: {decision['reason']}")
                self.unmet_repairs[point] = self.unmet_repairs.get(point, 0) + 1
                findings.append(dict(file="", where="other", mustFix=True,
                                     problem=f"Goal unmet: {point}", reason=decision["reason"]))
            self.unmet_points[point] = decision
        return findings + self.unmet_note_findings()

    def unmet_note_findings(self):
        return [dict(file=decision["file"], where="other", mustFix=True,
                     problem=f"Record this open goal point verbatim in {decision['file']} and commit: {point}")
                for point, decision in self.unmet_points.items()
                if decision.get("verdict") == "open"
                and not self.steps.committed_unmet_note(self.wt, decision["file"], point)]

    def unmet_note_repair(self):
        if findings := self.unmet_note_findings():
            return "Restore the required open goal notes and commit.\n" + compact(findings)

    def reopen_reviewed(self, probes, raised):
        """`probes` with each review finding of `raised` as the new finding it is."""
        chosen = [(i, finding) for i, finding in probes if (i, finding) in raised]
        renewed = {}
        for index, new in self.reopen([(finding["declined"], compact(finding)) for _, finding in chosen]).items():
            i, finding = chosen[index]
            new.problem = finding["problem"]
            renewed[i] = new
        return [(i, renewed.get(i, finding)) for i, finding in probes]

    def class_returned(self, must, held, earlier, unchanged):
        """Class once each must-fix finding that came back with nothing new (PROMPT.md §7.6).

        `unchanged` is the reason of an unchanged tree. One that lacks only a recording becomes a gap and
        leaves the findings returned; any other ends the run. One that names a holdout probe is not classed.
        One classed before is dropped only when the reviewer marks that nothing new bears on it."""
        public = unchanged and unchanged.partition("\n")[0]
        if unchanged and any(i in held for i, _ in must):
            self.end_review(unchanged, public)
        dropped = [(i, f) for i, f in must if i not in held and f.get("repeated") and f["problem"] in self.gapped]
        returned = [(i, f) for i, f in must if (i, f) not in dropped and (unchanged or i not in held and (
            f.get("repeated") and earlier or f["problem"] in self.previous_goal_findings))]
        full, places, reasons, problems = {}, {}, {}, set()
        for _, finding in returned:
            number = self.next_probe_number
            self.next_probe_number += 1
            said = compact({key: finding[key] for key in ("file", "line", "problem") if key in finding})
            full[number] = "\n".join([f"answered review finding raised again: {said}", *earlier])
            # A probe finding's text and place are for the probe author alone (PROMPT.md §7.4).
            places[number] = ("" if finding["where"] == "probe" else
                              f" at {finding['file']}" + (f":{finding['line']}" if "line" in finding else ""))
            if unchanged:
                reasons[number] = unchanged, public
            elif finding["problem"] in self.previous_goal_findings:
                reasons[number] = finding["problem"], finding["problem"]
            else:
                reasons[number] = full[number], f"answered review finding raised again{places[number]}"
            problems.add(finding["problem"])
        if full:
            self.class_as_gaps(full, places, reasons)
            self.gapped |= problems
        # A finding classed before that comes with something new is an open finding again.
        self.gapped -= {f["problem"] for i, f in must if (i, f) not in dropped + returned}
        return [pair for pair in must if pair not in dropped + returned]

    def class_as_gaps(self, full, places, reasons):
        """Make each returned finding of `full` a dispute with its gaps entry, or end the run.

        `reasons` gives the planner's and the public reason of each. The implementer gets the classifier's
        public statement, never the finding."""
        if self.phase != "Review":
            self.enter("Review")
        entries = self.classify_disputes(full)
        for number in full:
            if number not in entries:
                self.end_review(*reasons[number])
        for number, (path, gap) in entries.items():
            self.disputes[number] = f"answered review finding raised again{places[number]}: {gap}"
            self.gap_entries[number] = path, gap
        self.keep_disputes()

    def end_review(self, reason, public):
        """End the run stuck. The planner gets `reason`; the next run's implementer only `public`."""
        if self.planner:
            self.planner.update(status="stuck", reason=reason)
        self.stuck(reason, failure=public)

    def land_answer(self, directory, command):
        ran = self.run(directory, command, True)
        if ran and ran.get("exit") == 0 and ran.get("output") == ran.get("json"):
            return parsed(ran)

    def judge_failure(self, path):
        """harness/check-signature.md, version 1."""
        if not text(path) or "\0" in path:
            return None
        judge = self.step_name()
        answer = self.land_answer(self.wt, f"../../harness/check-signature {quote(path)}")
        units = answer and answer.get("units")
        if not isinstance(units, list) or not units:
            return None
        widths = {}
        for unit in units:
            if (not isinstance(unit, list) or len(unit) not in (1, 2)
                    or not all(text(s) and "\0" not in s for s in unit)
                    or widths.setdefault(unit[0], len(unit)) != len(unit)):
                return None
        signature = set(map(tuple, units))
        if len(signature) != len(units):
            return None
        self.steps.keep_signature(judge, self.step_name())
        return signature

    def failure_origin(self, path, signature):
        """harness/failure-origin.md, "Answer versions". Require an exact partition, and say in the
        log which condition a refused answer broke, without quoting a unit."""
        answer = self.land_answer(".", f"NASHI_CHECK_OUTPUT={quote(path)} harness/failure-origin "
                                  f"--version {ORIGIN_VERSION} {self.item}")
        if broken := self.broken_origin(answer, signature):
            self.steps.note_refusal("harness/failure-origin", broken)
            return None
        unobserved = answer.get("unobserved", [])
        if unobserved:
            self.planner.setdefault("unobservedVarying", []).extend(unobserved)
            self.planner["item"] = self.item
        if "record_error" in answer:
            self.planner.setdefault("observationErrors", []).append(answer["record_error"])
            self.planner["item"] = self.item
        if "observations" in answer:
            self.steps.keep_origin(self.step_name(), answer)
        return answer

    @staticmethod
    def broken_origin(answer, signature):
        """The condition that an answer of harness/failure-origin breaks, or None."""
        if not isinstance(answer, dict):
            return "no single JSON object from an exit status of 0"
        # Version 1 names no version.
        version = answer.get("version", 1)
        if type(version) is not int or version not in ORIGIN_FORMS:
            return "unknown answer version"
        groups = ORIGIN_FORMS[version]
        if extra := sorted(set(ORIGIN_FORMS[ORIGIN_VERSION]) - set(groups) & set(answer)):
            return f"version {version} has no group {', '.join(extra)}"
        remaining = signature.copy()
        for key in groups:
            if key not in answer and key not in ORIGIN_FORMS[1]:
                continue
            if not isinstance(answer.get(key), list):
                return f"the group {key} is not a list"
            for unit in answer[key]:
                if not isinstance(unit, list) or not all(isinstance(s, str) for s in unit):
                    return f"a unit of {key} is not a list of strings"
                if tuple(unit) not in remaining:
                    return f"a unit of {key} is not of the signature or stands twice"
                remaining.remove(tuple(unit))
        if remaining:
            return "a unit of the signature is in no group"
        if "unavailable" in answer:
            if not text(answer["unavailable"]):
                return "unavailable is not a text"
            if len(answer["item"] + answer.get("listed", [])) != len(signature):
                return "unavailable, but a unit is in neither item nor listed"
        for key in ("record_error", "base_unavailable"):
            if key in answer and not text(answer[key]):
                return f"{key} is not a text"
        unobserved = answer.get("unobserved", [])
        if not isinstance(unobserved, list):
            return "unobserved is not a list"
        varying = {tuple(unit) for unit in answer["varying"]}
        for entry in unobserved:
            if not isinstance(entry, dict) or set(entry) != {"unit", "reason"} or not text(entry["reason"]):
                return "an unobserved entry is not a unit and a reason"
            unit = entry["unit"]
            if (not isinstance(unit, list) or not all(isinstance(part, str) for part in unit)
                    or tuple(unit) not in varying):
                return "an unobserved unit is not in varying or stands twice"
            varying.remove(tuple(unit))
        return None

    def repair_summary(self, role, summary):
        if self.steps.names_holdout(self.wt, summary):
            summary = "See the committed changes in the item worktree."
        return f"{role}: {summary}"

    def landing_repair_prompt(self, output, origin, units, *, replay=False):
        if replay:
            lead = ("This patch-id already failed at landing. Read the saved judge output at "
                    f"{output} for context.")
        else:
            lead = f"`make check` failed at landing. Its output is {output}; read it for context."
        task = f"{lead} Fix only the following item failures in the item worktree and commit.\n{self.steps.repair_units(units)}"
        if origin.get("unavailable"):
            detail = self.steps.task_input(origin["unavailable"], "failure-origin diagnostic")
            task += f"\nharness/failure-origin could not judge ({detail}). All failures count as the item's."
        if origin.get("base_unavailable"):
            detail = self.steps.task_input(origin["base_unavailable"], "failure-origin replay diagnostic")
            task += (f"\nharness/failure-origin could not replay on the landing's base commit "
                     f"({detail}). What it could not show there counts as the item's.")
        others = dict(main=origin["main"], varying=origin["varying"])
        for key in ("listed", "repaired"):
            if origin.get(key):
                others[key] = origin[key]
        if any(others.values()):
            task += "\nThese failures are not yours. Leave them alone.\n" + self.steps.repair_units(others)
        return task

    def name_collision_areas(self, unit):
        if self.kind not in ("area", "baseline") or len(unit) != 2:
            return []
        command, detail = unit
        path, separator, areas = detail.rpartition(": ")
        if command != HOLDOUT_NAMES_LINT or not separator:
            return []
        module, _ = self.item.split("/")
        if path in (f"docs/spec/{self.item}.md", f"api-docs/{module}.json") or path.startswith((
            f"conformance/probes/{self.item}/", f"conformance/goldens/{self.item}/", f"Sources/{module}/",
        )):
            return [area for area in areas.split(", ") if re.fullmatch(AREA, area)]
        return []

    def repair_name_collisions(self, output, units):
        if any(tuple(unit) in self.answered_checks for unit in units):
            self.stuck(f"holdout name collision returned after the probe author answered in {self.item}")
        areas = sorted({area for unit in units for area in self.name_collision_areas(unit)})
        report = self.steps.landing_name_report(self.wt)
        task = (f"The lint {HOLDOUT_NAMES_LINT} failed in {self.item}. Read the judge output "
                f"at {output} and the sealed lint report at {report} in the item worktree. "
                "Promote the colliding holdout probes for these diagnostics and commit their replacements "
                "as required by your role. Describe the repair by area and return every affected holdout area in areas.\n"
                + self.steps.task_input(compact(units), "lint diagnostics", sealed=True))
        self.author(task, sealed=True, coverage_error=lambda answer: (
            None if sorted(answer.get("areas", [])) == areas
            else "Return every affected holdout area for the oracle request: " + compact(areas)
        ))
        self.answered_checks.update(map(tuple, units))
        self.completed("Spec and probes")
        self.request_goldens(areas)
        self.require_goldens(self.check_goldens())
        self.completed("Oracle")

    def overfit_before_review(self):
        """PROMPT.md §7.4 (ADR-0355). True when public probes were added and recorded for the
        overfit failure of the item's area, so that Work and this step come again. Nothing tells the
        implementer or the reviewer of the failure."""
        if not self.steps.overfit_check(self.wt, self.item) or not self.repair_overfit([self.item], before_review=True):
            return False
        self.completed("Spec and probes")
        self.request_goldens([self.item])
        self.require_goldens(self.check_goldens())
        self.completed("Oracle")
        return True

    def repair_overfit(self, areas, *, before_review=False):
        """Have the probe author add public probes for what the public set of `areas` leaves out.

        Nothing the author says is passed on: it has just read both sets. Before a Review, where the
        landing still decides, a used up bound or an author with nothing to add returns None."""
        names = ", ".join(areas)
        left = OVERFIT_PROBE_LIMIT - self.overfit_probes
        if left <= 0:
            if before_review:
                return None
            self.stuck(f"the overfit failure of {names} returned after {OVERFIT_PROBE_LIMIT} public probes "
                       "were added for it")
        self.enter("Spec and probes")
        before = self.steps.branch_tip(self.wt)
        judged = "check before the review" if before_review else "landing"
        task = OVERFIT_TASK.format(judged=judged, areas=names, left=left) + "\n" + QUARANTINED
        answer = self.steps.agent("nashi-probe-author", task, self.phase, f"probe-author: {self.item}",
                                  HANDOFF_WORK, validate=author_error,
                                  fresh_task=self.prompt(task, AUTHOR_GOAL), sealed=True)
        if answer.get("unmet") and not before_review:
            self.stuck(f"the probe author could not add public probes for the overfit failure of {names}")
        added = self.steps.overfit_repair(self.wt, before, areas)
        if added is None:
            self.stuck(f"the probe author's commits for the overfit failure of {names} change more than "
                       "new public probes and what goes with them")
        if not added:
            if before_review:
                return None
            self.stuck(f"the probe author found no public probe to add for the overfit failure of {names}")
        if len(added) > left:
            self.stuck(f"the probe author added more than {left} public probes for the overfit failure of {names}")
        self.overfit_probes += len(added)
        return (f"Probe author's repair: new public probes in {names} after the landing failed the overfit "
                "rule there, which PROMPT.md §7.4 allows also where the probe set is closed.")

    def repair_landing(self, output, origin, reports, *, replay=False, preland_task=None, overfits=frozenset()):
        def prompt(units):
            if preland_task is not None:
                return preland_task + "\n" + self.steps.repair_units(units)
            return self.landing_repair_prompt(output, origin, units, replay=replay)

        holdouts = {}
        ordinary, public_repairs = [], []
        overfit = sorted({unit[1] for unit in origin["item"] if tuple(unit) in overfits})
        for unit in origin["item"]:
            key = tuple(unit)
            if key in reports and check_owner(*unit, holdout=True) == "probe-author":
                if replay:
                    # The author already supplied the public repair for this failure.
                    public_repairs.append(unit)
                else:
                    holdouts[unit[1]] = reports[key]
            elif key not in overfits:
                ordinary.append(unit)
        repeated = [unit for unit in ordinary if tuple(unit) in self.answered_checks]
        if repeated and not replay and preland_task is None:
            self.stuck("check-failed: item failure returned after its owner answered",
                       failure=prompt(repeated))

        owned = {role: [] for role in ("spec-author", "probe-author", "implementer")}
        for unit in ordinary:
            owner = check_owner(*unit) or "implementer"
            owned[owner].append(unit)
        spec, probes, code = owned.values()
        code.extend(public_repairs)
        area_flow = self.kind in ("area", "baseline")
        if spec and not area_flow and not (probes or holdouts):
            code = spec + code
            spec = []

        earlier, findings, given = [], [], None
        if spec:
            task = prompt(spec)
            if area_flow:
                self.enter("Spec and probes")
                answer = self.steps.agent("nashi-spec-author", task, self.phase, f"spec: {self.item}", WORK,
                                          validate=lambda answer: work_error(answer) or open_point_error(self.steps, self.wt, answer),
                                          fresh_task=self.prompt(task, AUTHOR_GOAL))
                if unmet := answer.get("unmet"):
                    self.stuck(unmet)
                self.open_points.extend(open_points("spec-author", answer))
                earlier.append(self.repair_summary("Spec author's repair", answer["summary"]))
            else:
                findings, given, summary = self.implement(task, phase="Spec and probes")
                earlier.append(self.repair_summary("Implementer's spec repair", summary))

        if overfit:
            # An overfit failure is repaired from the public side, never by the implementer. Its
            # probes are recorded before the other probe repairs: a holdout ratchet repair of the
            # same area finds them existing, with goldens to judge them by.
            earlier.append(self.repair_overfit(overfit))
            self.completed("Spec and probes")
            self.request_goldens(overfit)
            self.require_goldens(self.check_goldens())
            self.completed("Oracle")

        task = None
        if code:
            task = (prompt(code) + "\n"
                    "Report failures caused by a probe or golden under probeFindings.")
            self.last_judge = task

        if probes or spec or holdouts:
            probe_tasks = [prompt(probes)] if probes else []
            if spec and not probes:
                probe_tasks.append("Update the probes for the spec repair described in this task.")
            task = self.probes(probe_tasks + findings, task, given=given, landing=True,
                               earlier=earlier, refresh=[self.item] if area_flow and spec else (),
                               holdouts=holdouts, judged=len(probe_tasks))
        elif overfit:
            self.landing_summaries = earlier
            if not self.args.get("baseline"):
                task = (task + "\n" if task else "") + (
                    f"Make the target follow what the new public probes of {', '.join(overfit)} record, "
                    "bring the memo in line, and commit.")
                task = self.steps.task_history(task, "Earlier landing repairs:", earlier)
        if preland_task is None:
            self.answered_checks.update(map(tuple, ordinary))
        for _, probes in holdouts.values():
            self.answered_holdouts.update(probes)
        return task, []

    def settle_disputes(self):
        """The dispute gate before Land (harness/item-result.md).

        Return the implementer task that writes the missing gaps entries of classified
        disputes, or None when no dispute keeps the item from Land.
        """
        new = {number: reason for number, reason in self.disputes.items() if number not in self.gap_entries}
        if new:
            if not self.probes_closed():
                self.stuck("")
            self.enter("Review")
            entries = self.classify_disputes(new)
            if entries.keys() != new.keys():
                self.stuck("")
            self.gap_entries.update(entries)
            self.keep_disputes()
        unwritten = [number for number in self.gap_entries
                     if number in new or not self.entry_written(number)]
        for number in unwritten:
            if number in self.handed:
                path = self.gap_entries[number][0]
                if number in self.settled:
                    self.disputes[number] = self.settled.pop(number)
                self.stuck(f"the gaps entry \"{self.marker(number)}\" is missing from {path}")
        if unwritten:
            self.handed.update(unwritten)
            return self.gaps_task(unwritten)
        self.settled.update(self.disputes)
        self.disputes.clear()
        self.keep_disputes()

    def marker(self, number):
        return f"Disputed probe finding {digest({**self.settled, **self.disputes}[number])}"

    def entry_written(self, number):
        path = self.gap_entries[number][0]
        ran = self.run(self.wt, f"git grep -q -F -e {quote(self.marker(number))} HEAD -- {path}", True)
        if not ran or ran.get("exit") not in (0, 1):
            self.defect(f"git grep could not look for the gaps entry in {path}")
        return ran["exit"] == 0

    def gaps_task(self, numbers):
        writes = []
        for number in numbers:
            path, gap = self.gap_entries[number]
            writes.append(f"In {path}, a line holding `{self.marker(number)}` for: {gap}\n{self.disputes.get(number) or self.settled[number]}")
        task = ("The reviewer classified the disputes below as asking only for a probe or a recording. Write each into its gaps file as open and commit, as PROMPT.md §7.6, "
                "\"When no rule explains the recordings\", says: what the oracle records, what the target gives "
                "and which recording could settle it. A new file starts with the SPDX comment and "
                "`# <Module>/<Area>`. Keep the quoted marker in each entry.")
        task += "\n\n" + self.steps.task_input("\n\n".join(writes), "gap entries")
        self.last_judge = task
        return task

    def classify_disputes(self, disputes):
        """The gaps entry, (file, statement), of each dispute that lacks only a probe or a recording."""
        task = ("Classify the disputes below: answered findings that came back with nothing new. This is no review "
                "of the diff: raise no finding and write no findings file. The probe set of the item is closed "
                "(PROMPT.md §7.6, Bound of the review). Give each dispute by its number one class. probe-only: "
                "it asks only for a probe or a recording. violation: it shows a "
                "violation of §2.3. crash: a crash or a hang. lost-data: lost data. wrong-result: a wrong result "
                "in ordinary use that a probe or golden on the branch, or the item's own command, shows. Leave "
                "out a dispute you cannot classify. With probe-only give gaps, the area's gaps file as "
                "docs/known-gaps/<Module>/<Area>.md, and gap, one public statement of the behavior left open "
                "(the member and the inputs), without a holdout probe's name, path, source or values.")
        task = self.steps.task_history(task, "Disputes to classify:", (
            f"Dispute {number}:\n{reason}" for number, reason in disputes.items()), sealed=True)
        task += f"\nGoal of the item: {self.goal}\nITEM: {self.item}"

        def validate(answer):
            if reason := classification_error(answer, disputes.keys()):
                return reason
            if self.steps.names_holdout(self.wt, compact(answer)):
                return HoldoutAnswer("the reviewer's classification of the disputes names a holdout probe")

        answer = self.steps.agent("nashi-reviewer", task, self.phase, f"disputes: {self.item}",
                                  CLASSIFICATION, validate=validate)
        return {entry["number"]: (entry["gaps"], entry["gap"])
                for entry in answer["disputes"] if entry["class"] == PROBE_ONLY}

    def land(self):
        if task := self.unmet_note_repair():
            return task, []
        if task := self.settle_disputes():
            return task, []
        # Track the current streak separately from recurrences across worker repairs.
        varying_streak = []
        retried_unable = False
        while True:
            reviewed_patch = None
            if self.failed_landings:
                reviewed_patch = self.steps.patch_id(self.wt)
                if repair := self.landing_repair(reviewed_patch):
                    self.continued = None
                    return repair
            self.enter("Land")
            if self.continued:
                # No pre-landing lints: their rebase would leave the commit that was checked.
                units, self.continued = self.continued, None
                code, land = self.land_when_root_clean(self.landing_command(" --listed"))
                if land.get("status") == "anew":
                    if code != 1 or not text(land.get("reason")):
                        self.defect("invalid anew report from harness/land")
                    varying_streak.clear()
                    self.land_over_listed(units)
                    continue
            else:
                code, land = self.preland()
                if land["status"] == "failed":
                    output = land["output"]
                    diagnostic = text(land.get("reason"))
                    detail = output + ("\n" + diagnostic if diagnostic else "")
                    signature = self.judge_failure(output)
                    if not signature:
                        self.defect(f"harness/check-signature gave no valid result for {detail}")
                    collisions = [unit for unit in sorted(signature) if self.name_collision_areas(unit)]
                    if collisions:
                        self.repair_name_collisions(output, collisions)
                        signature.difference_update(map(tuple, collisions))
                        if not signature:
                            continue
                    state = self.lints.record(signature)
                    task = ("Lints failed before landing. Read the output below, fix the cause in the item worktree and commit.\n"
                            f"{output}\n{REPEAT if state == 'warn' else ''}")
                    if state == "stuck":
                        self.stuck(f"pre-landing lints repeated three times in a row: {detail}",
                                   failure=task.rstrip() + ("\n" + diagnostic if diagnostic else ""))
                    origin = dict(item=sorted(signature), main=[], varying=[])
                    return self.repair_landing(output, origin, {}, preland_task=task.rstrip())
                if land["status"] == "passed":
                    # Pre-landing lints may have rebased the branch.
                    if task := self.unmet_note_repair():
                        return task, []
                    if repair := self.check_codex_sessions():
                        self.last_judge = repair
                        return repair, []
                    if reviewed_patch is not None and (patch := self.steps.patch_id(self.wt)) != reviewed_patch:
                        if repair := self.landing_repair(patch, may_continue=False):
                            return repair
                    if varying_streak:
                        previous_varying = [unit for landing in varying_streak for unit in landing]
                        checked_tip = self.steps.branch_tip(self.wt)
                        command = (f"harness/flaky resolve {quote(compact(previous_varying))}"
                                   f" {quote(checked_tip)} --new-listings")
                        listing_check = self.run(".", command, True)
                        listing_report = parsed(listing_check)
                        if (listing_report is None or listing_check["exit"] != 0
                                or type(listing_report.get("resolved")) is not bool):
                            listing_error = utf16_tail(listing_check["tail"]) if listing_check else "no answer"
                            self.defect(f"harness/flaky resolve gave no valid result: {listing_error}")
                        if listing_report["resolved"]:
                            # Main gained a listing while pre-landing lints were running.
                            continue
                    code, land = self.land_when_root_clean(self.landing_command())
            if land.get("clashes"):
                self.steps.keep_clashes(land["clashes"])
            if land.get("interface_differences"):
                # A defect of the reuse of the target's units (harness/target-reuse.md), for the planner to queue.
                self.planner.update(item=self.item, interfaceDifferences=sorted(
                    {*self.planner.get("interfaceDifferences", []), *land["interface_differences"]}))
            status = land.get("status", "undefined")
            if status != "check-failed":
                self.listed_landings = self.repaired_landings = 0
                varying_streak.clear()
            phases = land.get("phases")
            if status == "judge-unable" or (status == "check-failed" and isinstance(phases, dict) and "judge_unable" in phases):
                reason = phases.get("judge_unable") if isinstance(phases, dict) else None
                if code != 1 or not text(reason):
                    self.defect("invalid judge-unable result from harness/land")
                varying_streak.clear()
                if retried_unable:
                    self.finish("blocked", "landing judge unable after retry: " + reason)
                retried_unable = True
                continue
            oracle_waiting = isinstance(land.get("phases"), dict) and land["phases"].get("oracle_waiting") is True
            if status == "waiting-for-oracle" or (status == "check-failed" and oracle_waiting):
                if code != 1 or not oracle_waiting:
                    self.defect("invalid waiting-for-oracle result from harness/land")
                self.finish("waiting-for-oracle", "the app-tree oracle did not answer")
            if status == "merged":
                if code != 0 or not text(land.get("commit")):
                    self.defect("invalid merged report from harness/land")
                if self.kind in ("app", "fuzz"):
                    final = land.get("command")
                    if (not isinstance(final, dict) or type(final.get("exit")) is not int
                            or not isinstance(final.get("result"), str)):
                        self.defect("missing command verdict from harness/land")
                    self.planner.update(item=self.item, exit=final["exit"], result=final["result"])
                    if final["exit"] != 0:
                        self.planner.pop("fuzz", None)
                        self.planner.update(commit=land["commit"])
                        self.stuck(f"command exited {final['exit']} on landed commit {land['commit']}:\n"
                                   + final["result"])
                self.steps.drop_clashes(self.item)
                self.finish("landed", land["commit"])
            if status == "error" and code == 1 and text(land.get("reason")):
                self.landing_error("harness/land", land)
            if status == "unmet-note-missing":
                if code == 1 and (task := self.unmet_note_repair()):
                    return task, []
                self.defect("invalid unmet-note-missing report from harness/land")
            if status == "conflict":
                if code != 1 or land.get("item") != self.item or land.get("pending") is not True:
                    self.defect("invalid pending conflict report from harness/land")
                restored_areas = self.owned_rebase(land)
                if restored_areas is not None:
                    self.goldens_restored(restored_areas)
                # The cycle checks Codex sessions and reviews the resolved tree.
                return None, []
            if status == "dirty":
                if code != 1 or not valid_paths(land, self.item):
                    self.defect("invalid dirty report from harness/land")
                self.last_judge = self.dirty_repair(land)
                return self.last_judge, []
            elif status == "check-failed":
                if code != 1:
                    self.defect("invalid check-failed report from harness/land")
                judge = self.step_name()
                signature = self.judge_failure(land.get("output"))
                if not signature:
                    self.defect("harness/check-signature gave no valid result for the failed landing")
                reports = self.steps.landing_holdouts(self.wt, judge)
                returned = [key for key, (_, probes) in reports.items() if probes & self.answered_holdouts]
                # Where main has moved, the failure may be one it has repaired since: ask first.
                if returned and not self.steps.behind_main(self.wt):
                    self.holdout_returned(returned)
                origin = self.failure_origin(land["output"], signature)
                if not origin:
                    self.defect("harness/failure-origin gave no valid result for the failed landing")
                if key := land.get("landing_row"):
                    self.steps.keep_landing_origin(key, judge, signature, origin)
                main, varying = origin["main"], origin["varying"]
                repaired = origin.get("repaired", [])
                self.holdout_returned([key for key in returned if list(key) not in repaired])
                repeated = self.varying_bases.keys() & map(tuple, varying)
                if varying:
                    base = self.steps.start_git(self.wt, "merge-base", "refs/heads/main", "HEAD").stdout.strip()
                    self.varying_bases.update((tuple(unit), base) for unit in varying)
                    self.varying_landings.append(varying)
                if repaired or origin["item"] or not (main or varying):
                    varying_streak.clear()
                if repaired and not (origin["item"] or main):
                    self.land_over_repaired(varying, repaired, origin.get("listed", []))
                    continue
                self.repaired_landings = 0
                if not (origin["item"] or main or varying):
                    # harness/land goes on with a check it kept; only a landing anew counts.
                    if land.get("continuable") is True:
                        self.continued = origin["listed"]
                    else:
                        self.land_over_listed(origin["listed"])
                    continue
                self.listed_landings = 0
                if not origin["item"]:
                    if main:
                        prior = [unit for landing in varying_streak for unit in landing]
                        units = dict.fromkeys(map(tuple, prior + varying))
                        self.planner.update(item=self.item, failures=dict(main=main, varying=[list(unit) for unit in units]))
                        self.finish("blocked", "check also failed on main")
                    varying_streak.append(varying)
                    if not repeated and len(varying_streak) < 4:
                        continue
                    reason = ("varying units repeated: " + compact(sorted(repeated)) if repeated
                              else "only varying failures on four consecutive landings")
                    reason += "; varying units by landing: " + compact(self.varying_landings)
                    self.planner.update(item=self.item, failures=dict(
                        main=[], varying=[list(unit) for unit in self.varying_bases]))
                    self.finish("blocked", reason, varying_bases=list(self.varying_bases.values()))
                failed_patch = self.steps.patch_id(self.wt)
                collisions = [unit for unit in origin["item"] if self.name_collision_areas(unit)]
                if collisions:
                    self.repair_name_collisions(land["output"], collisions)
                    origin = dict(origin, item=[unit for unit in origin["item"] if unit not in collisions])
                    if not origin["item"]:
                        continue
                saved = self.steps.step_output(judge).with_suffix(".judge.out")
                overfits = self.steps.landing_overfits(judge)
                self.failed_landings[failed_patch] = (saved, origin, reports, overfits)
                if land.get("continuable") is True:
                    self.continuable.add(failed_patch)
                else:
                    self.continuable.discard(failed_patch)
                return self.repair_landing(land["output"], origin, reports, overfits=overfits)
            elif status == "judge-changed":
                paths = land.get("paths")
                if code != 1 or not isinstance(paths, list) or not paths or not all(text(path) for path in paths):
                    self.defect("invalid judge-changed report from harness/land")
                self.stuck(status + ": " + ", ".join(paths[:5]))
            else:
                self.defect(f"invalid status from harness/land: {compact(status)}")

    def land_when_root_clean(self, command):
        """Asks for the landing again while the root checkout is dirty, up to ROOT_WAIT_TOTAL_S in all.

        Returns the exit status and report of the first landing that ends otherwise."""
        waited, dirty = 0, set()
        self.steps.drop_root_wait(self.item)
        while True:
            ran = self.run(".", command)
            land = parsed(ran)
            if land is None:
                self.defect("harness/land gave no result: " + (utf16_tail(ran["tail"]) if ran else "no answer"))
            if land.get("status") != "root-dirty":
                return ran["exit"], land
            seconds, paths = land.get("root_wait_s"), land.get("paths")
            if (ran["exit"] != 1 or type(seconds) not in (int, float) or not 1 <= seconds < float("inf")
                    or not isinstance(paths, list) or not paths or not all(text(path) for path in paths)):
                self.defect("invalid root-dirty report from harness/land")
            if land.get("clashes"):
                self.steps.keep_clashes(land["clashes"])
            waited += seconds
            dirty.update(paths)
            named = sorted(dirty)
            said = ", ".join(named[:5]) + (f" and {len(named) - 5} more" if len(named) > 5 else "")
            if waited >= ROOT_WAIT_TOTAL_S:
                self.steps.drop_root_wait(self.item)
                # An end from outside keeps the completed Review; the dispatcher queues the item again on
                # this reason (harness/item-result.md).
                self.finish("stuck", f"root-dirty: waited {round(waited)} seconds to land for a clean root "
                            f"checkout; dirty: {said}", kind="outside")

    def record_apps(self):
        """Return the next implementer task after the app-recording step, or None."""
        private = self.records_private()
        if not private and not (self.records_apps() and self.steps.app_recording_requested(self.wt, self.slug)):
            return None
        ran = self.run(self.wt, f"../../harness/app-recording {self.milestone} {self.item}", True)
        report = parsed(ran) or {}
        status, code = report.get("status"), (ran or {}).get("exit")
        paths = report.get("paths")
        listed = isinstance(paths, list) and all(text(path) for path in paths)
        if code == 0 and (status == "none" or status == "current" and listed):
            if private and paths:
                return self.finish_passing_app()
            return None
        if code == 0 and status == "recorded" and listed and paths:
            path_list = self.steps.task_input("\n".join(paths), "recording paths")
            if private:
                answers = self.steps.task_input(compact(report.get("answers", [])), "private recording results")
                return ("The flow had the oracle record the item's private scenarios; the recordings are in the "
                        "app's ignored directory, not in git:\n" + path_list + "\n"
                        + answers + "\nReplay them, finish what of the item's goal "
                        "they decide, and commit what git takes. Never edit a recording.")
            return ("The flow committed the oracle's recordings of the item's test app at:\n" + path_list
                    + "\nRead them, finish what of the item's goal they decide, and commit. Never edit them.")
        if code == 0 and status == "waiting" and listed:
            self.finish("waiting-for-oracle", "the app recording is waiting for the oracle")
        error, final = text(report.get("error")), report.get("final")
        if code == 1 and status == "refused" and error and type(final) is bool:
            if final:
                self.stuck("the app recording was refused a third time: " + error)
            head, separator, message = error.partition("\n\n") if error.startswith("Failed step: ") else ("", "", error)
            preview = head + separator + task_prefix(message, 1024).split("\n", 1)[0]
            error = self.steps.task_input(error, "app recording refusal", preview=preview)
            if private:
                return (f"The flow could not record the item's private scenario:\n{error}\n"
                        "Repair the scenario or its fixtures in the item worktree.")
            return (f"The flow could not record the item's test app:\n{error}\n"
                    f"Repair the app or Tests/app-recordings/{self.slug}.json in the item worktree and commit.")
        tail = utf16_tail(ran["tail"]) if ran else "no answer"
        self.defect(f"harness/app-recording gave no valid result (exit {code}): {tail}")

    def finish_passing_app(self):
        """Ends an app item with nothing to commit as landed once its command passes.

        Returns the implementer task for a worktree with uncommitted changes, which ending would remove."""
        if self.steps.branch_changes(self.wt, []) or self.steps.behind_main(self.wt):
            return None
        status = self.steps.start_git(self.wt, "status", "--porcelain", "--untracked-files=all").stdout
        if status:
            if self.uncommitted_app.record([(status,)]) == "stuck":
                self.stuck("the implementer left the same uncommitted changes three times:\n" + utf16_tail(status, 1500))
            return ("The item worktree has uncommitted changes. Commit what belongs to the item and remove the "
                    "rest:\n" + utf16_tail(status, 1500))
        match = re.search(r"`([^`]+)`", self.goal)
        ran = self.run(self.wt, match[1])
        if not ran:
            self.defect("the run gave no answer")
        if ran["exit"] == 0:
            self.planner.update(exit=0, result=ran.get("json") or utf16_tail(ran["tail"], 1500))
            self.finish_clean_command("the app command passed")

    def cycle(self):
        self.reviews = 0
        self.review_round = self.steps.review_rounds(self.item)
        self.previous_goal_findings = set()
        self.previous_verdict_work = []
        self.unmet_repairs = {}
        # Problem texts of returned review findings this run classed as gaps.
        self.gapped = set()
        self.lints = History()
        self.uncommitted_app = History()
        self.answered_checks = set()
        self.answered_holdouts = set()
        self.overfit_probes = 0
        self.landing_probes = set()
        self.landing_probe_failures = History()
        self.failed_landings = {}
        self.varying_bases = {}
        self.varying_landings = []
        self.returned_landings = set()
        self.listed_landings = 0
        self.repaired_landings = 0
        # The patch-ids whose failed check harness/land kept, and the listed units it is to go on over.
        self.continuable = set()
        self.continued = None
        self.landing_summaries = []
        self.review_holdouts = ()
        initial = self.args.get("initial")
        self.oracle_paths = [oracle_path(initial["oracle"])] if initial else []
        self.requested_areas = {self.item} if initial else set()
        self.regression_failures = History()
        self.stale_fuzz_runs = History()
        task = self.start()
        work = self.resume not in ("Review", "Land") and not self.args.get("baseline")
        if self.start_findings:
            task = self.probes(self.start_findings, task, given=frozenset())
        probes = []
        if self.resume == "Land":
            task, probes = self.land()
        reported = History()
        while True:
            if probes:
                task = self.probes(probes, task, review_holdouts=self.review_holdouts)
                self.review_holdouts = ()
            while task:
                work = True
                findings, given, _ = self.implement(task)
                while session_repair := self.check_codex_sessions(after_implementer=True):
                    self.last_judge = session_repair
                    more_findings, _, _ = self.implement(session_repair)
                    findings.extend(more_findings)
                if not findings:
                    break
                state = reported.record(
                    (finding.identity if isinstance(finding, WithheldFinding) else None, finding)
                    for finding in findings)
                if state == "stuck":
                    self.stuck("implementer probe findings repeated three times in a row")
                task = self.probes(findings, warn=state == "warn", given=given)
            if self.resume != "Review" or work:
                if task := self.check_codex_sessions():
                    self.last_judge = task
                    probes = []
                    continue
            if work:
                if task := self.check_fuzz_regressions():
                    probes = []
                    continue
                if task := self.record_apps():
                    self.last_judge = task
                    probes = []
                    continue
                self.completed("Work")
                work = False
            self.resume = None
            if self.overfit_before_review():
                probes, task = [], None
                if not self.args.get("baseline"):
                    task = (f"New public probes of {self.item} are on the branch, with their goldens. Make the "
                            "target follow what they record, bring the memo in line, and commit.")
                continue
            task, probes = self.review()
            if not task and not probes:
                self.completed("Review")
                task, probes = self.land()


def flow(args, steps):
    item = Item(args, steps)
    try:
        item.cycle()
    except Finished as end:
        return end.args[0]
