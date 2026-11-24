#!/bin/bash
# SPDX-License-Identifier: Apache-2.0
# The oracle run on the Mac (PROMPT.md §7.2): checks the environment against ORACLE_ENV.json,
# builds OracleHost.app with the probes asked for, runs them three times on the dedicated
# simulator device, and writes goldens and quarantine lines. The work is done by
# oracle/OracleHost/run.py; oracle/OracleHost/README.md states the command line, the exit
# statuses, and every format. This script only finds the Python that comes with Xcode.
set -u
here=$(cd "$(dirname "$0")" && pwd -P) || exit 4
python=$(xcrun -f python3 2>/dev/null) || python=$(command -v python3) || python=
if [ -z "$python" ] || [ ! -x "$python" ]; then
  echo "oracle/run.sh: no python3 was found through xcrun or on PATH; nothing is installed to get one (PROMPT.md §2.4)" >&2
  exit 4
fi
exec "$python" "$here/OracleHost/run.py" "$@"
