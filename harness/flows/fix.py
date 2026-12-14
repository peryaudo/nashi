# SPDX-License-Identifier: Apache-2.0
"""Implement, review, repair and land one item (harness/item-result.md, version 1)."""
import re

from flow_common import (AREA, AUTHOR_GOAL, IMPLEMENTER_GOAL, QUARANTINED, WORK,
                         area_error, author_error, canonical, compact, digest, open_points,
                         parse_json, text, utf16_tail, work_error)

META = {
    'name': 'fix',
    'description': 'One fix, fuzz or app item: build, implement (or run), review, apply findings, land',
    'whenToUse': 'BACKLOG items of kind fix, fuzz or app. args: {id, kind, goal, milestone}. Returns {status: landed|stuck|blocked|waiting-for-oracle|conflict-limit, item, branch, reason, forPlanner?} (harness/item-result.md, version 1). The area workflow runs it for its implement-review-land part.',
    'phases': [{ 'title': 'Start' }, { 'title': 'Spec and probes' }, { 'title': 'Oracle' }, { 'title': 'Work' }, { 'title': 'Review' }, { 'title': 'Land' }],
}

RAISED_AGAIN = "raisedAgain"
ALREADY_ANSWERED = "alreadyAnswered"
HANDOFF_WORK = {
    **WORK,
    'properties': {
        **WORK['properties'],
        RAISED_AGAIN: { 'type': 'array', 'items': { 'type': 'integer' }, 'description': 'implementer only: numbers of answered probe findings you still raise, empty when none' },
        ALREADY_ANSWERED: { 'type': 'array', 'items': { 'type': 'integer' }, 'description': 'probe author only: prior finding numbers that the present findings raise again' },
    },
}
FINDING_LOCATIONS = ['code', 'probe', 'other']
REVIEW = {
    'type': 'object',
    'properties': { 'findings': { 'type': 'array', 'items': { 'type': 'object', 'properties': {
        'file': { 'type': 'string' }, 'line': { 'type': 'integer' }, 'problem': { 'type': 'string' }, 'mustFix': { 'type': 'boolean' }, 'where': { 'type': 'string', 'enum': FINDING_LOCATIONS },
    }, 'required': ['file', 'problem', 'mustFix', 'where'] } } },
    'required': ['findings'],
}


AREA_OF_FILE = re.compile(
    r"(?:^|/)(?:conformance/(?:probes|holdout|goldens(?:/_holdout)?|regressions)/([A-Za-z0-9_][^/\s]*/[A-Za-z0-9_][^/\s]*)/"
    r"|docs/spec/([A-Za-z0-9_][^/\s]*/[A-Za-z0-9_][^/\s]*)\.md\Z)")
MAX_FAILED_LANDINGS = 8
MAX_CODEX_CHECK_FAILURES = 8
LONG_RUN_PATHS = (
    "harness/long-run",
    "harness/long_run_client.py",
    "harness/long_run_worker.py",
    "harness/agent-run",
    ".claude/hooks/codex.py",
)
RESUME_PATHS = ("harness/agent-run", ".claude/hooks/codex.py")


class CodexCheck:
    def __init__(self, paths):
        self.paths = paths
        self.commit = None
        self.failure = None
        self.repeats = 0
        self.failures = 0


REPEAT = "This failure repeated. The previous repair changed nothing of this failure. Reconsider the cause before trying again."
PROBE_REPEAT = ("The previous repair changed nothing of this failure. Each named probe must be changed, "
                "discarded with `tools/conform --discard` when allowed below, or answered with the reason it cannot be.")


def parsed(ran):
    try:
        value = parse_json(ran["json"])
        return value if isinstance(value, dict) else None
    except (KeyError, TypeError, ValueError):
        return None


def finding_number_error(answer, key, available):
    numbers = answer.get(key, [])
    if not isinstance(numbers, list) or any(type(n) is not int or n not in available for n in numbers):
        return f"expected an array of available finding numbers in {key}"
    if len(set(numbers)) != len(numbers):
        return f"duplicate finding number in {key}"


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


def work_answer_text(answer):
    fields = []
    for key, value in answer.items():
        if key == "probeFindings" and value:
            fields.extend(f"probeFindings[{index}]:\n{finding}" for index, finding in enumerate(value))
        else:
            fields.append(f"{key}:\n{value if isinstance(value, str) else compact(value)}")
    return "\n".join(fields).encode("utf-8", "backslashreplace").decode("utf-8")


def with_history(task, heading, entries):
    history = "\n\n".join(entries)
    return f"{task}\n\n{heading}\n{history}" if history else task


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


def valid_paths(report, item):
    """harness/land-result.md, version 1."""
    paths = report.get("paths")
    return (report.get("item") == item and type(report.get("protected")) is bool
            and isinstance(paths, list) and paths
            and all(isinstance(p, str) and "\0" not in p and
                    all(part not in ("", ".", "..") for part in p.split("/")) for p in paths)
            and len(set(paths)) == len(paths))


def quote(path):
    return "'" + path.replace("'", "'\\''") + "'"


def probe_failure(unit):
    # A ratchet failure identifies a behavior. Only a probe check or a
    # diagnostic against a probe file identifies work for the probe author.
    return (unit[0] in ("tools/gen-registry --check", "tools/conform --goldens")
            or len(unit) == 2 and re.search(r"(?:^|[\s/:])conformance/(?:probes|holdout|goldens)/", unit[1]))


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


class Finished(Exception):
    """End this item, including from inside a repair loop."""


class Item:
    def __init__(self, args, steps):
        self.args, self.steps = args, steps
        self.item, self.kind = args["id"], args["kind"]
        self.goal, self.milestone = args["goal"], args["milestone"]
        self.slug = self.item.replace("/", "_")
        self.wt = f".worktrees/{self.slug}"
        # area.py hands over in Oracle, including on a refused request.
        self.phase = "Oracle" if args.get("started") else None
        self.planner = {}
        self.reviews = 0
        self.previous_goal_finding = False
        self.probe_answers = {}
        self.work_probe_numbers = set()
        self.open_points = list(args.get("open_points", []))
        self.work_history = []
        self.review_history = []
        self.review_pending = False
        self.checks, self.lints = History(), History()
        self.failed_landings = 0
        startup = args.get("startup", {})
        self.step = startup.get("step", 0)
        self.conflicts = startup.get("conflicts", 0)
        self.last_dirty = startup.get("last_dirty")
        self.dirty_warned = startup.get("dirty_warned", False)
        self.start_findings = list(startup.get("start_findings", []))
        self.work_history.extend(startup.get("work_history", []))
        self.codex_checks = startup.get("codex_checks")
        if self.codex_checks is None:
            self.codex_checks = {"long-run": CodexCheck(LONG_RUN_PATHS), "resume": CodexCheck(RESUME_PATHS)}
        self.oracle_paths = [oracle_path(args["initial"]["oracle"])] if args.get("initial") else []

    def finish(self, status, reason):
        result = dict(status=status, item=self.item, branch=f"item/{self.slug}", reason=reason)
        if self.planner:
            result["forPlanner"] = self.planner
        raise Finished(result)

    def stuck(self, reason):
        self.finish("stuck", reason)

    def enter(self, phase):
        self.phase = phase
        self.steps.phase(phase)

    def step_name(self):
        return f"{self.slug}-{self.step}"

    def run(self, directory, command, capture=False):
        self.step += 1
        return self.steps.shell(self.step_name(), directory, command, self.phase,
                                capture=capture)

    def prompt(self, task, guidance):
        return (f"{task}\nGoal of the item: {self.goal}\nMilestone (for commit subjects): M{self.milestone}"
                f"\n{guidance}\nITEM: {self.item}")

    def with_open_points(self, task):
        return with_history(task, "Open goal points reported by workers:", self.open_points)

    def author(self, task):
        self.enter("Spec and probes")

        def validate(answer):
            return author_error(answer) or finding_number_error(answer, ALREADY_ANSWERED, self.probe_answers)

        task = with_history(task, "Earlier probe findings and your answers:",
                            (f"Probe finding {number}:\n{exchange}" for number, exchange in self.probe_answers.items()))
        answer = self.steps.agent("nashi-probe-author", self.prompt(f"{task}\n{QUARANTINED}", AUTHOR_GOAL),
                                self.phase, f"probe-author: {self.item}", HANDOFF_WORK, validate=validate)
        if unmet := answer.get("unmet"):
            self.stuck(unmet)
        self.open_points.extend(open_points("probe-author", answer))
        return answer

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
                self.stuck("harness/repair-sources gave no valid answer")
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
                f"{warning}\n{source}\ntools/conform --goldens:\n{check.get('output') or check['tail']}")
            self.request_goldens(repaired.get("areas", []))
            check = self.check_goldens()
        if not check:
            self.stuck("tools/conform --goldens gave no answer")
        if check["exit"] != 0:
            self.stuck(f"tools/conform --goldens failed (exit {check['exit']}):\n{check['tail']}")

    def request_area(self, area, oracle):
        previous, warned = None, False
        while True:
            if oracle is None:
                oracle = self.run(self.wt, f"harness/oracle-request --area {area}", True)
            path = oracle and oracle.get("exit") == 2 and oracle_path(oracle)
            if not path:
                return oracle
            head = self.run(self.wt, "git rev-parse --verify HEAD", True)
            commit = head and head.get("output")
            if not head or head.get("exit") != 0 or not isinstance(commit, str) or not re.fullmatch(
                    r"[0-9a-f]{40}|[0-9a-f]{64}", commit):
                self.stuck("git rev-parse could not identify the commit before repair")
            if previous:
                diff = self.run(self.wt, f"git diff --quiet --no-ext-diff {previous} {commit} -- "
                                f"conformance/probes/{area} conformance/holdout/{area}")
                if not diff or diff.get("exit") not in (0, 1):
                    self.stuck("git diff could not compare the committed probe trees")
                if warned and diff["exit"] == 0:
                    self.stuck(f"oracle refused {area} again, committed probe trees unchanged")
                warned = diff["exit"] == 0
            previous = commit
            self.author(
                f"The oracle refused {area}. Read the full result from the repository root:\n{path}\n{PROBE_REPEAT if warned else ''}\n"
                "If the error points to a declaration report, read it in the item worktree. Resolve conflicting top-level declarations without changing what the probes ask.\n"
                "Repair the probe tree and commit. Never delete a probe by hand. For a case collision, preserve the question and use git mv to give the new probe "
                f"without a golden or passing line a distinct name, updating its function name as needed. The flow will request {area} again.")
            self.enter("Oracle")
            oracle = None

    def request_goldens(self, areas, refused=None):
        if area_error(areas):
            self.stuck("invalid or duplicate oracle area from the probe author")
        if refused is None:
            self.enter("Oracle")
        paths = []
        for area in areas:
            oracle = self.request_area(area, refused)
            if not oracle:
                self.stuck("the oracle run gave no answer")
            if oracle["exit"] == 6:
                self.finish("waiting-for-oracle", "the Mac is unreachable")
            if oracle["exit"] not in (0, 1):
                self.stuck(f"oracle-refused (exit {oracle['exit']}): {utf16_tail(oracle['tail'])}")
            committed = self.run(self.wt, f"../../harness/commit-goldens {self.milestone} {area}")
            if not committed or committed["exit"] != 0:
                tail = utf16_tail(committed["tail"]) if committed else "no answer"
                self.stuck(f"the goldens of {area} could not be committed: {tail}")
            paths.append(oracle_path(oracle))
        if paths:
            self.oracle_paths = paths

    def stop_on_answered(self, numbers, given):
        for number in numbers:
            if number in given:
                self.stuck("answered probe finding raised again: " + self.probe_answers[number])

    def probes(self, findings, task=None, *, warn=False, given=None):
        warning = "\n" + REPEAT if warn else ""
        authored = self.author("Answer these findings in the probes or the spec memo of the item (repair, add, or say why not), and commit. "
                               "Return every Module/Area needing an oracle request in areas. "
                               "In alreadyAnswered, give the earlier numbers of any findings here that you have already answered.\n"
                               + compact(findings) + warning)
        answer = work_answer_text(authored)
        if given is not None:
            if self.steps.names_holdout(self.wt, answer):
                self.stuck("the probe author's answer names a holdout probe")
            self.stop_on_answered(authored.get(ALREADY_ANSWERED, []), given)
        for finding in findings:
            number = len(self.probe_answers) + 1
            original = finding if isinstance(finding, str) else compact(finding)
            exchange = f"{original}\nProbe author's answer:\n{answer}"
            self.probe_answers[number] = exchange
            # Findings routed directly to the author can include protected review text.
            if given is not None:
                self.work_history.append(f"Probe finding {number}:\n{exchange}")
                self.work_probe_numbers.add(number)
        self.request_goldens(authored.get("areas", []))
        self.require_goldens(self.check_goldens())
        if self.args.get("baseline"):
            return task
        # A mixed review needs one implementation after probe repairs.
        return (task + "\n" if task else "") + (
            "Make the public probes pass, bring the memo in line, and commit.")

    def implement(self, task):
        self.enter("Work")
        if self.args.get("baseline"):
            task += "\nThis is a baseline repair. Write nothing under Sources/."
        given = frozenset(self.work_probe_numbers)

        def validate(answer):
            return work_error(answer) or finding_number_error(answer, RAISED_AGAIN, given)

        prompt = with_history(task, "Earlier implementer handoffs:", self.work_history)
        if self.open_points and self.steps.names_holdout(self.wt, "\n".join(self.open_points)):
            self.stuck("an open goal point names a holdout probe")
        task_text = self.prompt(self.with_open_points(prompt), IMPLEMENTER_GOAL)
        done = self.steps.agent("nashi-implementer", task_text, self.phase, f"implementer: {self.item}",
                                HANDOFF_WORK, validate=validate)
        if unmet := done.get("unmet"):
            self.stuck(unmet)
        self.open_points.extend(open_points("implementer", done))
        self.stop_on_answered(done.get(RAISED_AGAIN, []), given)
        if self.review_pending:
            response = {"summary": done["summary"], "probeFindings": done.get("probeFindings", [])}
            self.review_history[-1].append("Implementer's answer:\n" + work_answer_text(response))
            self.review_pending = False
        return done.get("probeFindings", []), given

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
            self.stuck(f"git rev-parse could not identify the commit for the Codex {name} check")
        status = self.run(self.wt, "git status --porcelain --untracked-files=all -- " + " ".join(check.paths), True)
        if not status or status.get("exit") != 0 or not isinstance(status.get("output"), str):
            self.stuck(f"git status could not verify the Codex {name} paths are clean")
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
            self.stuck(f"{command} gave no valid result: " +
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
        return dict(step=self.step, conflicts=self.conflicts, last_dirty=self.last_dirty,
                    dirty_warned=self.dirty_warned, start_findings=self.start_findings,
                    work_history=self.work_history, codex_checks=self.codex_checks)

    def start_worktree(self):
        kept = self.steps.kept_branch(self.slug)
        self.enter("Start")
        # Check stdout separately before the driver combines it with diagnostics.
        command = (f'worktree=$(harness/item start {self.item}) || '
                   '{ code=$?; echo "$worktree"; exit "$code"; }; '
                   '[[ -n "$worktree" ]] || { echo "no worktree printed"; exit 1; }; '
                   f'[[ "$worktree" == "$PWD/{self.wt}" && ! -L "$worktree" && -f "$worktree/.git" ]] || '
                   f'{{ echo "expected worktree {self.wt}"; exit 1; }}')
        started = self.run(".", command)
        if not started:
            self.stuck("harness/item start gave no answer")
        if started["exit"] != 0:
            self.stuck(f"harness/item start failed (exit {started['exit']}): {utf16_tail(started['tail'])}")
        return kept and self.steps.behind_main(self.wt)

    def start_rebase(self, *, defer_protected=False):
        if self.phase != "Start":
            self.enter("Start")
        while True:
            before = self.steps.branch_tip(self.wt)
            try:
                _, land = self.preland(rebase_only=True)
            finally:
                self.steps.record_start_rebase(before, self.steps.branch_tip(self.wt))
            status = land["status"]
            if status == "clean":
                return []
            if status == "conflict" and land["protected"] and defer_protected:
                return land["paths"]
            task = self.rebase_repair(land)
            findings, _ = self.implement(task)
            self.start_findings.extend(findings)
            while repair := self.check_codex_sessions(after_implementer=True):
                findings, _ = self.implement(f"{task}\n{repair}")
                self.start_findings.extend(findings)
            self.work_history.append(task)
            self.enter("Start")

    def start(self):
        if not self.args.get("started"):
            if self.start_worktree():
                self.start_rebase()
            if not self.run(self.wt, "make build"):
                self.stuck("the first build gave no answer")

        initial, refused = self.args.get("initial"), self.args.get("refused")
        if refused:
            self.request_goldens([self.item], refused)
        self.require_goldens(initial.get("check") if initial else self.check_goldens())

        if self.kind in ("fuzz", "app"):
            self.enter("Work")
            match = re.search(r"`([^`]+)`", self.goal)
            if not match:
                self.stuck("the goal of a fuzz or app item must name its command between backquotes")
            ran = self.run(self.wt, match[1])
            if not ran:
                self.stuck("the run gave no answer")
            self.planner = dict(item=self.item, exit=ran["exit"], result=ran.get("json") or utf16_tail(ran["tail"], 1500))
        elif not self.args.get("baseline"):
            return "Do the item: implement it in the item worktree and commit."

    def review_check(self, command, prefix):
        ran = self.run(self.wt, command)
        if not ran:
            self.stuck(prefix + "the runner gave no answer")
        if ran["exit"] != 0:
            self.stuck(prefix + f"exit {ran['exit']}: {utf16_tail(ran['tail'])}")
        return parsed(ran) or {}

    def naming_holdout(self, findings):
        # harness/review-findings.md, version 3. Only the digest goes on the command line.
        expected = digest(canonical(findings))
        prefix = "the check of the review findings for holdout probe names gave no valid answer: "
        answer = self.review_check(f"../../harness/findings-holdout {expected}", prefix)
        held = answer.get("holdout")
        if (type(answer.get("count")) is int and answer["count"] == len(findings)
                and answer.get("digest") == expected and isinstance(held, list)
                and all(type(i) is int and 0 <= i < len(findings) for i in held)):
            return set(held)
        self.stuck(prefix + "exit 0 with an answer whose count, indexes or digest are not those of the findings given")

    def carrier_findings(self, probes, held):
        """ADR-0055 (b) 2. Report unlisted areas to the planner, redacting held findings."""
        prefix = "the check of the branch for a carrier's probe findings gave no valid answer: "
        state = self.review_check("../../harness/carrier-areas", prefix)
        listed = state.get("listed")
        if type(state.get("sources")) is not bool or not isinstance(listed, list) or not all(isinstance(a, str) for a in listed):
            self.stuck(prefix + "exit 0 with an answer that is not {sources, listed}")
        remaining, told = [], []
        for i, finding in probes:
            match = AREA_OF_FILE.search(finding.get("file", ""))
            area = (match[1] or match[2]) if match else None
            if state["sources"] and finding.get("where") == "probe" and area and area not in listed:
                if i in held:
                    told.append(dict(area=area, namesHoldoutProbe=True))
                else:
                    told.append(dict(area=area, **{k: finding[k] for k in ("file", "line", "problem") if k in finding}))
            else:
                remaining.append((i, finding))
        if told:
            self.planner.setdefault("probeFindings", []).extend(told)
            self.planner.update(item=self.item, note="review findings in probes of areas not in conformance/TARGET_AREAS.txt, "
                                "which this item changing Sources/ may not answer (ADR-0055 (b) 2); queue a baseline item of each area")
        return remaining

    def review(self):
        self.enter("Review")
        self.reviews += 1
        file = f"{self.wt}/conformance/holdout/.review-findings.json"
        task = (f"Review the item's diff. Before you answer, write the findings of your answer to {file}, "
                "below the repository root, with the Write tool, as harness/review-findings.md states.")
        task = with_history(task, "Earlier reviews and implementer answers:",
                            ("\n".join(exchange) for exchange in self.review_history))
        if self.open_points:
            task = self.with_open_points(task)
            task += ("\nDefer an open point whose only remaining requirement is verification by the landing judges. "
                     "The judges run after review. Report any concrete gap the available evidence shows in the branch "
                     "as a must-fix Goal unmet: finding.")
        review = self.steps.agent("nashi-reviewer", f"{task}\nGoal of the item: {self.goal}\nITEM: {self.item}",
                                  self.phase, f"review {self.reviews}: {self.item}", REVIEW, validate=review_error)
        findings = review["findings"]
        self.review_history.append(["Review findings:\n" + compact(findings)])
        self.review_pending = False
        must = [(i, f) for i, f in enumerate(findings) if f.get("mustFix")]
        if not must:
            self.previous_goal_finding = False
            return None, []
        # Keep indexes in the complete review, including findings that need no repair.
        held = self.naming_holdout(findings)
        probes = [(i, f) for i, f in must if f.get("where") == "probe" or i in held]
        code = [f for i, f in must if f.get("where") != "probe" and i not in held]
        goal_finding = next((f["problem"] for f in code
                             if f["where"] == "other" and f["problem"].startswith("Goal unmet: ")), None)
        if goal_finding and self.previous_goal_finding:
            self.stuck(goal_finding)
        self.previous_goal_finding = goal_finding is not None
        if self.kind == "fix" and any(f.get("where") == "probe" for _, f in probes):
            probes = self.carrier_findings(probes, held)
        task = None
        if code:
            task = ("Apply these must-fix review findings and commit. Report under probeFindings any you cannot settle without changing a probe.\n"
                    + compact(code))
        self.review_pending = bool(task or probes)
        return task, [f for _, f in probes]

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
        """harness/failure-origin.md, version 1. Require an exact partition."""
        answer = self.land_answer(".", f"NASHI_CHECK_OUTPUT={quote(path)} harness/failure-origin {self.item}")
        remaining = signature.copy()
        for key in ("item", "main", "varying"):
            if not answer or not isinstance(answer.get(key), list):
                return None
            for unit in answer[key]:
                if not isinstance(unit, list) or not all(isinstance(s, str) for s in unit) or tuple(unit) not in remaining:
                    return None
                remaining.remove(tuple(unit))
        if "unavailable" in answer and (not text(answer["unavailable"]) or len(answer["item"]) != len(signature)):
            return None
        return None if remaining else answer

    def landing_error(self, tool, result, output=None):
        reason = f"{tool}: {result['reason']}" + (": " + output if output else "")
        if result.get("cause") in ("git-lock", "rebase-in-progress", "merge-driver"):
            self.planner.update(status="blocked", reason=reason)
            self.finish("blocked", reason)
        self.stuck(reason)

    def preland(self, *, rebase_only=False):
        """Read a result from the shared Start and pre-landing rebase command."""
        option = "--rebase-only " if rebase_only else ""
        ran = self.run(".", f"harness/preland-lints {option}{self.item}", True)
        land = parsed(ran)
        if land is None or ran.get("output") != ran.get("json"):
            detail = f"exit {ran['exit']}: {utf16_tail(ran['tail'])}" if ran else "no answer"
            self.stuck(f"harness/preland-lints gave no valid result: {detail}")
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
        if code != 1 or status not in ("dirty", "conflict") or not valid_paths(land, self.item):
            self.stuck(f"invalid report from harness/preland-lints (exit {code})")
        return code, land

    def check_tasks(self, output, origin, state):
        code, probes = [], []
        for unit in origin["item"]:
            (probes if probe_failure(unit) else code).append(unit)

        def prompt(units):
            task = (f"`make check` failed at landing. Its output is {output}; read it for context. "
                    f"Fix only the following item failures in the item worktree and commit.\n{compact(units)}")
            if origin.get("unavailable"):
                task += f"\nharness/failure-origin could not judge ({origin['unavailable']}). All failures count as the item's."
            if origin["main"] or origin["varying"]:
                task += "\nThese failures are not yours. Leave them alone.\n" + compact(dict(main=origin["main"], varying=origin["varying"]))
            if state == "warn":
                task += "\n" + REPEAT
            return task

        task = None
        if code:
            task = (prompt(code) + "\nA failure named only by area is of the holdout: fix the behavior the area's memo specifies. "
                    "Report failures caused by a probe or golden under probeFindings.")
        return task, [prompt(probes)] if probes else []

    def count_conflict(self):
        self.conflicts += 1
        if self.conflicts == 4:
            self.finish("conflict-limit", "four rebase conflicts in one run")

    def rebase_repair(self, land):
        paths = compact(land["paths"])
        if land["status"] == "conflict":
            if land["protected"]:
                self.stuck("conflict: " + ", ".join(land["paths"]))
            self.count_conflict()
            return (f"Landing stopped at a rebase conflict in {paths}. In the item worktree run `git rebase main`, "
                    "resolve the conflict by hand keeping both sides' intent, continue the rebase, check that it builds, and leave the worktree clean.")

        if land["protected"]:
            self.stuck(f"dirty: protected path among {paths}")
        if self.args.get("baseline"):
            self.stuck(f"dirty: baseline item {paths}")
        key = set(land["paths"])
        if self.dirty_warned and key == self.last_dirty:
            self.stuck(f"dirty: same paths three times in a row {paths}")
        self.dirty_warned, self.last_dirty = key == self.last_dirty, key
        task = (f"Landing found uncommitted changes in {paths}. Inspect them in the item worktree. "
                "Commit work that belongs to the item and drop any unintended changes, leaving the worktree clean.")
        return task + ("\n" + REPEAT if self.dirty_warned else "")

    def land(self):
        # Only a varying failure retries the same tree without another review.
        previous_varying = None
        while True:
            self.enter("Land")
            code, land = self.preland()
            if land["status"] == "failed":
                output = land["output"]
                signature = self.judge_failure(output)
                if not signature:
                    self.stuck(f"harness/check-signature gave no valid result for {output}")
                state = self.lints.record(signature)
                if state == "stuck":
                    self.stuck(f"pre-landing lints repeated three times in a row: {output}")
                task = ("Lints failed before landing. Read the output below, fix the cause in the item worktree and commit.\n"
                        f"{output}\n{REPEAT if state == 'warn' else ''}")
                return task, []
            if land["status"] == "passed":
                # Pre-landing lints may have rebased the branch.
                if repair := self.check_codex_sessions():
                    return repair, []
                ran = self.run(".", f"harness/land {self.item}")
                land = parsed(ran)
                if land is None:
                    self.stuck("harness/land gave no result: " + (utf16_tail(ran["tail"]) if ran else "no answer"))
                code = ran["exit"]
            status = land.get("status", "undefined")
            if status == "merged":
                self.finish("landed", land["commit"])
            if status == "error" and code == 1 and text(land.get("reason")):
                self.landing_error("harness/land", land)
            if status in ("dirty", "conflict"):
                if code != 1 or not valid_paths(land, self.item):
                    self.stuck(f"invalid {status} report from harness/land")
                return self.rebase_repair(land), []
            elif status == "check-failed":
                if code != 1:
                    self.stuck("invalid check-failed report from harness/land")
                signature = self.judge_failure(land.get("output"))
                if not signature:
                    self.stuck("harness/check-signature gave no valid result for the failed landing")
                origin = self.failure_origin(land["output"], signature)
                if not origin:
                    self.stuck("harness/failure-origin gave no valid result for the failed landing")
                main, varying = origin["main"], origin["varying"]
                if not origin["item"]:
                    if not main and not previous_varying:
                        previous_varying = varying
                        continue
                    union = {tuple(unit): unit for unit in (previous_varying or []) + varying}
                    self.planner.update(item=self.item, failures=dict(main=main, varying=list(union.values())))
                    self.finish("blocked", "check also failed on main" if main else "only varying failures on two consecutive landings")
                state = self.checks.record(origin["item"])
                if state == "stuck":
                    self.stuck("check-failed: same failure three times in a row")
                self.failed_landings += 1
                if self.failed_landings == MAX_FAILED_LANDINGS:
                    self.stuck(f"{MAX_FAILED_LANDINGS} failed landings, failed differently each time")
                return self.check_tasks(land["output"], origin, state)
            else:
                self.stuck(status + (": " + ", ".join(land["paths"][:5]) if "paths" in land else ""))

    def cycle(self):
        task = self.start()
        if self.start_findings:
            task = self.probes(self.start_findings, task, given=frozenset())
        probes = []
        repair = None
        reported = History()
        while True:
            if probes:
                task = self.probes(probes, task)
            while task:
                findings, given = self.implement(task)
                while session_repair := self.check_codex_sessions(after_implementer=True):
                    more_findings, _ = self.implement(f"{task}\n{session_repair}")
                    findings.extend(more_findings)
                if repair:
                    self.work_history.append(repair)
                    repair = None
                if not findings:
                    break
                state = reported.record((finding,) for finding in findings)
                if state == "stuck":
                    self.stuck("implementer probe findings repeated three times in a row")
                task = self.probes(findings, warn=state == "warn", given=given)
            if task := self.check_codex_sessions():
                repair, probes = task, []
                continue
            task, probes = self.review()
            if not task and not probes:
                task, probes = self.land()
            repair = task


def flow(args, steps):
    item = Item(args, steps)
    try:
        item.cycle()
    except Finished as end:
        return end.args[0]
