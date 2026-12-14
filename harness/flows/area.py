# SPDX-License-Identifier: Apache-2.0
from flow_common import (INITIAL_AUTHOR_GOAL, QUARANTINED, WORK, Finished, ItemStart,
                         author_error, open_points, text, utf16_tail, work_error)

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

    if startup.start_worktree():
        startup.start_rebase()

    def write_area():
        extra = " This is a baseline area: write nothing under Sources/." if baseline else ""
        suffix = f"\nGoal of the item: {goal}\nMilestone (for commit subjects): M{milestone}\nITEM: {item}"
        task = ("Write the spec memo, the api-docs entries and the API declarations of the area, and commit."
                + extra + "\n" + INITIAL_AUTHOR_GOAL + suffix)
        spec = steps.agent("nashi-spec-author", task, "Spec and probes", f"spec: {item}", WORK,
                           validate=spec_error, fresh_task=task)
        if isinstance(spec, str):
            spec = {}
        if spec.get("unmet"):
            return spec["unmet"], []
        task = ("Write the compile probes and the public and holdout probes of the area from its spec memo, and commit.\n"
                + QUARANTINED)
        probes = steps.agent("nashi-probe-author", task, "Spec and probes", f"probes: {item}", WORK,
                             validate=author_error, fresh_task=task + "\n" + INITIAL_AUTHOR_GOAL + suffix)
