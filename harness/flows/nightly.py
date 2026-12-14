# SPDX-License-Identifier: Apache-2.0
import re
import shlex

from flow_common import parse_json, utf16_tail

META = {
    'name': 'nightly',
    'description': 'Record the full nightly or a scoped probe confirmation on main',
    'whenToUse': 'The dispatcher starts a due nightly with {date} (YYYY-MM-DD) or confirms varying probes with {confirm} (area names). Returns the JSON result of tools/nightly.',
    'phases': [{ 'title': 'Nightly' }],
}


def flow(args, steps):
    if "confirm" in args:
        areas = args["confirm"]
        if (not isinstance(areas, list) or not areas or any(not isinstance(area, str)
                or not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*/[A-Za-z][A-Za-z0-9_]*", area) for area in areas)):
            raise ValueError("expected areas for probe confirmation")
        item = "varying-confirm"
        command = "tools/nightly --confirm " + shlex.quote(",".join(areas))
    else:
        date = args["date"]
        item = f"nightly-{date}"
        command = "tools/nightly " + shlex.quote(date)
    steps.phase("Nightly")
    ran = steps.shell(item, ".", command, "Nightly")
    code, tail = ran["exit"], utf16_tail(ran["tail"])
    if ran["json"]:
        result = parse_json(ran["json"])
        if code == 0 or result.get("status") == "failed":
            return result
        reason = f"tools/nightly exited {code}\n{tail}"
    else:
        reason = tail or f"no answer from tools/nightly (exit {code})"
    return dict(status="failed", item=item, reason=reason)
