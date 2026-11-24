# Known gaps

Things Nashi does not do, with the reason. Entries are added by the decision rules of PROMPT.md §3.

| Gap | Reason | Since |
|---|---|---|
| Everything | No framework has been implemented yet; M0 only set up the project. | 2026-11-23 |
| HEIC / HEVC image decoding | Patent-royalty codec; never bundled. Available only as an optional external library when one is installed (PROMPT_AMENDMENTS item 20, ADR-0012); absent otherwise. Not yet implemented. | 2026-11-23 |

## Foundation (baseline areas, before M4)

Public probes whose golden the toolchain's Foundation does not match on Linux (FAIL or TRAP at the baseline gate, PROMPT_AMENDMENTS item 24). They stay out of `PASSING.txt` and are queued under M4 in `BACKLOG.md`.

- 2026-11-24 `Foundation/IndexSet` (11): `compile_init_integersIn_rangeSet`, `filtered_in_range_gap`, `init_rangeset_basic`, `init_rangeset_negative`, `init_rangeset_range_view`, `range_view_of_empty`, `range_view_of_generic_partial_from`, `range_view_of_indexes`, `range_view_of_lower_bound_in_gap`, `range_view_of_whole`, `range_view_of_whole_equals_plain`.
- 2026-11-24 `Foundation/URLComponents` (3): `compile_URLQueryItem_reference_type`, `password_set_encodes`, `user_set_encodes`.
- 2026-11-24 `Foundation/Measurement` (1): `hash_non_dimension`.
- 2026-11-24 `Foundation/IndexSet`: the 17 conformance-requirement members added to api-docs in review (`description`, `hashValue`, `==`, `init(arrayLiteral:)`, `ReferenceType`, the `Index` comparisons, ...) point at the conformance compile probes; no compile probe binds each member to its documented type (out-of-scope part of a must-fix finding, cycle 11).
- 2026-11-24 `Foundation/IndexSet`, `Foundation/URLComponents`: probes that record several values under one id, and compile probes that cannot tell a `Range<Int>` overload from the generic one or verify `@discardableResult`, were kept as they are (declined in review, cycle 11; the memos state the limits).

## Harness

Findings left open by PROMPT_AMENDMENTS item 22(d): real, but none makes a judge give a wrong verdict.

- 2026-11-24 `harness/build-daemon`: a probe build that includes the holdout leaves diagnostics and probe names in `.harness/build/` and `.build/out`, which no hook closes to implementers; needs a sealed build mode or a hook rule (from `M1/linux-probe-runner`).
- 2026-11-24 `harness/oracle-request`: a job naming holdout probes is written to `oracle/queue/<id>.json`, not below a holdout-named directory as R56 words it; the hook keeps implementers out of `oracle/queue` instead (from `M1/holdout-hook-oracle-dirs`).
- 2026-11-24 `harness/oracle-daemon`, `oracle/run.sh`: the oracle report on standard output still carries holdout ids, statuses, and diagnostics; the daemon reads only that (from `M1/OracleHost`).
- 2026-11-24 `harness/oracle-daemon`: a holdout probe's screenshots lie under `<work>/shots/<id>/` on the Mac, a path that names the probe (from `M1/OracleHost`).
- 2026-11-24 `tools/comparator`: a quarantined holdout probe's id goes into the public `conformance/quarantine.txt`; there is no protected holdout list (from `M1/OracleHost`).
- 2026-11-24 `tools/gen-registry`: the JSON table on standard output includes holdout rows, and `oracle/OracleHost/run.py` and `conformance/ProbeKit/Linux/runner.py` read it that way; a change that withheld them failed `make check` in cycle 9 because those two readers were not changed with it (from `M1/gen-registry`).
- 2026-11-24 shard worktrees: `tools/conform` leaves untracked `conformance/STATUS.json` and `PASSING.txt` in a shard, and `make check` run there then stops at `tools/readme-check` (status block out of date); the merge queue's worktree is not affected (from `M1/target-apps`, `M1/baseline-gate`).
- 2026-11-24 merge queue: a unit whose first commit creates `api-docs/<Module>.json` is sent back with a modify/delete conflict when a sibling area of the same module has not merged yet, and `area-loop` then reverts reviewed work; in cycle 11 the supervisor restored `Foundation/IndexSet` and `Foundation/URLComponents` under their trailers and merged them through `harness/merge-request` (ADR-0020). Since `08631c8` the merge queue answers such a conflict as lost and nothing is reverted; the request is made again once the sibling has merged.
- 2026-11-24 `tools/api-usage`: `docs/api-usage.md` holds the 300 most referenced types and members without totals or module attribution, so a cumulative top-95% list cannot be read from it; `--check` compares only names and commits where the clones are absent; a long member chain costs quadratic time; module qualifiers, associated types and own nested types are counted as types (review of `M1/api-usage`, cycle 11, none must-fix).
