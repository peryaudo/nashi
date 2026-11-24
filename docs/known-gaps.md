# Known gaps

Things Nashi does not do, with the reason. Entries are added by the decision rules of PROMPT.md §3.

| Gap | Reason | Since |
|---|---|---|
| Everything | No framework has been implemented yet; M0 only set up the project. | 2026-11-23 |
| HEIC / HEVC image decoding | Patent-royalty codec; never bundled. Available only as an optional external library when one is installed (PROMPT_AMENDMENTS item 20, ADR-0012); absent otherwise. Not yet implemented. | 2026-11-23 |

## Harness

Findings left open by PROMPT_AMENDMENTS item 22(d): real, but none makes a judge give a wrong verdict.

- 2026-11-24 `harness/build-daemon`: a probe build that includes the holdout leaves diagnostics and probe names in `.harness/build/` and `.build/out`, which no hook closes to implementers; needs a sealed build mode or a hook rule (from `M1/linux-probe-runner`).
- 2026-11-24 `harness/oracle-request`: a job naming holdout probes is written to `oracle/queue/<id>.json`, not below a holdout-named directory as R56 words it; the hook keeps implementers out of `oracle/queue` instead (from `M1/holdout-hook-oracle-dirs`).
- 2026-11-24 `harness/oracle-daemon`, `oracle/run.sh`: the oracle report on standard output still carries holdout ids, statuses, and diagnostics; the daemon reads only that (from `M1/OracleHost`).
- 2026-11-24 `harness/oracle-daemon`: a holdout probe's screenshots lie under `<work>/shots/<id>/` on the Mac, a path that names the probe (from `M1/OracleHost`).
- 2026-11-24 `tools/comparator`: a quarantined holdout probe's id goes into the public `conformance/quarantine.txt`; there is no protected holdout list (from `M1/OracleHost`).
- 2026-11-24 `tools/gen-registry`: the JSON table on standard output includes holdout rows, and `oracle/OracleHost/run.py` and `conformance/ProbeKit/Linux/runner.py` read it that way; a change that withheld them failed `make check` in cycle 9 because those two readers were not changed with it (from `M1/gen-registry`).
- 2026-11-24 shard worktrees: `tools/conform` leaves untracked `conformance/STATUS.json` and `PASSING.txt` in a shard, and `make check` run there then stops at `tools/readme-check` (status block out of date); the merge queue's worktree is not affected (from `M1/target-apps`, `M1/baseline-gate`).
