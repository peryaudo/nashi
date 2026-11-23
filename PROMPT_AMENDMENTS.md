# PROMPT_AMENDMENTS — supplementary interpretations of PROMPT.md

Read next after `PROMPT.md`. Each entry interprets a gap or ambiguity conservatively and never touches §2.

1. **Holdout goldens (§6.4, §8.3).** §6.4 puts all goldens in `conformance/goldens/<Module>/<Area>/`, but §8.3 requires a hook that keeps implementers from the goldens of holdout probes. Holdout goldens are stored in `conformance/goldens/_holdout/<Module>/<Area>/<name>.json`.
2. **Daemon exemptions (§8.3).** "Other than by the oracle daemon / build daemon" is realized by the daemons being ordinary processes started by `harness/oracle-request` and `harness/build-request`. No tool call is ever exempt.
3. **Role of an agent (§8.3).** The role is `NASHI_ROLE` when set, otherwise the subagent type (`nashi-implementer` is role `implementer`). A session with neither is treated as the supervisor.
4. **`task-loop` (§4.3).** M1 and later contain infrastructure work that is not an API area (ProbeKit, the comparator, the oracle). It runs through an added workflow `task-loop`: implement, adversarial review, fix, `make check`, merge.
5. **`make conform` before M1 (§4.1).** The comparator is M1 work. Until it exists, `make conform` fails with a message, and `make check` runs without the ratchet.
6. **Clean container for `readme-check` (§8.2).** No container runtime is available inside the agent's container. `tools/readme-check` runs the README commands in a fresh export of `HEAD` in a temporary directory.
7. **Cycle numbering (§4.2).** The first interactive session only bootstraps M0 and is not a supervisor cycle. Cycles are numbered from 1 by `harness/supervisor`, and `harness/usage.jsonl` starts there.
8. **Critical-path directories (§4.4.2).** The list names "the root class, memory management, the Swift–ObjC bridge, RunLoop" and "the core files" of three engines without paths. `harness/critical-paths.txt` reserves `Sources/Foundation/{Root,Memory,Bridge,RunLoop}/`, `Sources/UIKit/AutoLayout/Solver/`, `Sources/SwiftUI/Graph/`, and `Sources/QuartzCore/Compositor/`; that code must be placed there.
9. **Stricter git rules (§2.4).** "Commit by explicitly specifying only the files you yourself changed" is enforced by rejecting `git commit -a` and blanket `git add`; adding remotes and private worktrees are rejected too.
10. **Backlog sections (§5).** `BACKLOG.md` may hold sections for later milestones under `## M<n>` headings; `tools/next-work` returns only items under the current milestone's heading.
11. **Recording workflow results (§4.2 step 5).** Workflow scripts cannot write files, so the supervisor records their results: `tools/next-work --record`, `tools/next-work --yield`, and appending review findings to `harness/review-findings.jsonl`. The procedure is in `harness/CYCLE.md`.
