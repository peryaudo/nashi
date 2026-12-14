# SPDX-License-Identifier: Apache-2.0
from flow_common import QUARANTINED, utf16_tail
from flows.fix import WORK, author_error

META = {
    'name': 'area',
    'description': 'One API area: spec, probes, oracle, implement, adversarial review, apply findings, land',
    'whenToUse': 'BACKLOG items of kind area or baseline (PROMPT.md §7.6). args: {id, kind, goal, milestone}, id <Module>/<Area>. A baseline item writes memo, api-docs, probes and goldens and skips the implementation. Returns {status: landed|stuck|blocked|waiting-for-oracle|conflict-limit, item, branch, reason, forPlanner?} (harness/item-result.md, version 1).',
    'phases': [{ 'title': 'Start' }, { 'title': 'Spec and probes' }, { 'title': 'Oracle' }, { 'title': 'Work' }, { 'title': 'Review' }, { 'title': 'Land' }],
}


def flow(args, steps):
    item, kind, goal, milestone = (args[k] for k in ("id", "kind", "goal", "milestone"))
    slug = item.replace("/", "_")
    wt = f".worktrees/{slug}"
    baseline = kind == "baseline"

    def result(status, reason):
        return dict(status=status, item=item, branch=f"item/{slug}", reason=reason)

    def run(name, directory, command, phase):
        return steps.shell(f"{slug}-{name}", directory, command, phase, capture=phase == "Oracle")

    steps.phase("Start")
    started = run("start", ".", f"harness/item start {item}", "Start")
    if not started or started["exit"] != 0:
        return result("stuck", "harness/item start failed: " + (utf16_tail(started["tail"]) if started else "no answer"))

    def write_area():
        extra = " This is a baseline area: write nothing under Sources/." if baseline else ""
        suffix = f"\nGoal of the item: {goal}\nMilestone (for commit subjects): M{milestone}\nITEM: {item}"
        steps.agent("nashi-spec-author",
                    "Write the spec memo, the api-docs entries and the API declarations of the area, and commit."
                    + extra + suffix, "Spec and probes", f"spec: {item}")
        return steps.agent("nashi-probe-author",
                           "Write the compile probes and the public and holdout probes of the area from its spec memo, and commit.\n"
                           + QUARANTINED + suffix, "Spec and probes", f"probes: {item}", WORK, validate=author_error)

    steps.phase("Spec and probes")
    _, authored = steps.parallel(lambda: run("build", wt, "make build", "Start"), write_area)
    if unmet := authored.get("unmet"):
        return result("stuck", unmet)

    steps.phase("Oracle")
    oracle = run("oracle", wt, f"harness/oracle-request --area {item}", "Oracle")
    if not oracle:
        return result("stuck", "the oracle run gave no answer")
    follow = dict(id=item, kind=kind, goal=goal, milestone=milestone, started=True, baseline=baseline)
    if oracle["exit"] == 2:
        return steps.workflow("fix", dict(follow, refused=oracle))
    if oracle["exit"] == 6:
        return result("waiting-for-oracle", "the Mac is unreachable")
    if oracle["exit"] not in (0, 1):
        return result("stuck", f"oracle-refused (exit {oracle['exit']}): {utf16_tail(oracle['tail'])}")
    # A parked branch may predate the commit script. Run the root checkout's.
    committed = run("goldens", wt, f"../../harness/commit-goldens {milestone} {item}", "Oracle")
    if not committed or committed["exit"] != 0:
        tail = utf16_tail(committed["tail"]) if committed else "no answer"
        return result("stuck", f"the goldens could not be committed: {tail}")
    check = run("check", wt, "tools/conform --goldens", "Oracle")
    return steps.workflow("fix", dict(follow, initial=dict(oracle=oracle, check=check)))
