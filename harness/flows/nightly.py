# SPDX-License-Identifier: Apache-2.0
from flow_common import parse_json, utf16_tail

META = {
    'name': 'nightly',
    'description': 'The full run of every probe on main: re-baseline the passing lists, queue regressions',
    'whenToUse': 'Started by the supervisor when main has advanced and the last nightly ended more than about 24 hours ago. args: {date} (YYYY-MM-DD). Returns the one JSON line of tools/nightly.',
    'phases': [{ 'title': 'Nightly' }],
}


def flow(args, steps):
    date = args["date"]
    item = f"nightly-{date}"
    steps.phase("Nightly")
    ran = steps.shell(item, ".", f"tools/nightly {date}", "Nightly")
    code, tail = ran["exit"], utf16_tail(ran["tail"])
    if ran["json"]:
        result = parse_json(ran["json"])
        if code == 0 or result.get("status") == "failed":
            return result
        reason = f"tools/nightly exited {code}\n{tail}"
    else:
        reason = tail or f"no answer from tools/nightly (exit {code})"
    return dict(status="failed", item=item, reason=reason)
