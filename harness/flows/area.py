# SPDX-License-Identifier: Apache-2.0
from flow_common import (INITIAL_AUTHOR_GOAL, QUARANTINED, WORK, Finished, ItemStart,
                         author_error, compact, open_points, text, utf16_tail, work_error)

# After Start, resume from the checkpoint selected under harness/item-result.md.
# Enter the first phase on any doubt. Land is always required.
META = {
    'name': 'area',
    'description': 'One API area: spec, probes, oracle, implement, adversarial review, apply findings, land',
    'whenToUse': 'BACKLOG items of kind area or baseline (PROMPT.md §7.6). args: {id, kind, goal, milestone}, id <Module>/<Area>. A baseline item writes memo, api-docs, probes and goldens and skips the implementation. Returns {status: landed|stuck|blocked|waiting-for-oracle|conflict-limit, item, branch, reason, forPlanner?} (harness/item-result.md, version 1).',
    'phases': [{ 'title': 'Start' }, { 'title': 'Spec and probes' }, { 'title': 'Oracle' }, { 'title': 'Work' }, { 'title': 'Review' }, { 'title': 'Land' }],
}


def spec_error(answer):
    # Accept the spec author's original unstructured answer during the transition.
    if isinstance(answer, str):
        return None if text(answer) else "expected a non-empty JSON string"
    return work_error(answer)


def flow(args, steps):
    item = ItemStart(dict(args, baseline=args["kind"] == "baseline"), steps)
    try:
        return run_area(item)
    except Finished as end:
        return end.args[0]


def run_area(startup):
    args, steps = startup.args, startup.steps
    item, kind, goal, milestone = (args[k] for k in ("id", "kind", "goal", "milestone"))
    slug = item.replace("/", "_")
    wt = f".worktrees/{slug}"
    baseline = kind == "baseline"

    def result(status, reason):
        return dict(status=status, item=item, branch=f"item/{slug}", reason=reason)

    def run(name, directory, command, phase):
        return steps.shell(f"{slug}-{name}", directory, command, phase, capture=phase == "Oracle")

    paths = startup.start_rebase(defer_protected=True) if startup.start_worktree() else []
    conflict = (f"The Start rebase encountered conflicts in {compact(paths)}. "
                "Do first what the goal tells you to bring in line with main.\n") if paths else ""

    def write_area():
        extra = " This is a baseline area: write nothing under Sources/." if baseline else ""
        suffix = f"\nGoal of the item: {goal}\nMilestone (for commit subjects): M{milestone}\nITEM: {item}"
        spec = steps.agent("nashi-spec-author",
                           "Write the spec memo, the api-docs entries and the API declarations of the area, and commit."
                           + extra + "\n" + conflict + INITIAL_AUTHOR_GOAL + suffix,
                           "Spec and probes", f"spec: {item}", WORK, validate=spec_error)
        if isinstance(spec, str):
            spec = {}
        if spec.get("unmet"):
            return spec["unmet"], []
        probes = steps.agent("nashi-probe-author",
                             "Write the compile probes and the public and holdout probes of the area from its spec memo, and commit.\n"
                             + QUARANTINED + "\n" + conflict + INITIAL_AUTHOR_GOAL + suffix,
                             "Spec and probes", f"probes: {item}", WORK, validate=author_error)
        return probes.get("unmet"), open_points("spec-author", spec) + open_points("probe-author", probes)

    resume = startup.resume_from()
    if resume == "Spec and probes":
        steps.phase("Spec and probes")
        _, (unmet, points) = steps.parallel(lambda: run("build", wt, "make build", "Start"), write_area)
        if unmet:
            return result("stuck", unmet)
        startup.open_points.extend(points)
        startup.completed("Spec and probes")
        if paths:
            startup.start_rebase()
        resume = "Oracle"

    follow = dict(id=item, kind=kind, goal=goal, milestone=milestone, started=True, baseline=baseline,
                  open_points=startup.open_points, startup=startup.startup_state(), resume=resume)
    if resume != "Oracle":
        return steps.workflow("fix", follow)
    steps.phase("Oracle")
    oracle = run("oracle", wt, f"harness/oracle-request --area {item}", "Oracle")
    if not oracle:
        startup.defect("the oracle run gave no answer")
    if oracle["exit"] == 2:
        return steps.workflow("fix", dict(follow, refused=oracle))
    if oracle["exit"] == 6:
        return result("waiting-for-oracle", "the Mac is unreachable")
    if oracle["exit"] not in (0, 1):
        startup.defect(f"oracle-refused (exit {oracle['exit']}): {utf16_tail(oracle['tail'])}")
    # A parked branch may predate the commit script. Run the root checkout's.
    committed = run("goldens", wt, f"../../harness/commit-goldens {milestone} {item}", "Oracle")
    if not committed or committed["exit"] != 0:
        tail = utf16_tail(committed["tail"]) if committed else "no answer"
        startup.defect(f"the goldens could not be committed: {tail}")
    check = run("check", wt, "tools/conform --goldens", "Oracle")
    return steps.workflow("fix", dict(follow, initial=dict(oracle=oracle, check=check)))
