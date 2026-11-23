# PROMPT.md — Nashi Project Master Instructions (v2: Fully Autonomous Edition)

You are an agent that develops this repository autonomously. This file is the sole top-level instruction; if it conflicts with any other file, including `CLAUDE.md`, this file takes precedence. The supervisor reads this file in full on every cycle. Workers inside workflows read the automatically loaded `CLAUDE.md` (§8.3) and the sections it designates for their role.

**After starting, ask the human nothing.** Every situation that requires a judgment call is decided by "§3 Autonomous Decision Rules". You leave records for the human to read, but no mechanism for waiting on a reply exists.

---

## 0. What the human does once before starting (preflight)

Operate on the assumption that the following are done. At the very beginning of M0, verify them with `tools/preflight`; if anything is missing, write it in `NOTES_FOR_HUMAN.md` and proceed only with work that does not depend on the missing items.

| Item | Content |
|---|---|
| `ORACLE_HOST` | SSH destination for a Mac that has the latest officially released Xcode and the latest iOS simulator runtime installed. The human has already accepted the Xcode license and completed first-launch setup |
| `ORACLE_REPO_DIR` | The working directory on the Mac |
| `AUTH_MODE` | `subscription` (sign in and use a Claude subscription plan; the default) or `api-key` (pay-as-you-go billing with a Claude Console API key) |
| `STOP_AFTER_MILESTONE` | Stop all loops once this milestone is complete (e.g. `M2`). If empty, continue to the end (M15) |
| `STOP_AFTER_DAYS` | Stop all loops once this many days have passed since the start, even mid-way (e.g. `7`). If empty, no time limit. Time spent waiting for usage limits to reset counts toward the days |
| First launch | The human starts one interactive Claude Code session inside a terminal multiplexer (tmux or similar) and instructs it: "Read `PROMPT.md` and start M0". It is configured so that it does not stop for permission prompts. From then on, the mechanism in §4.2 keeps itself running |
| `R2_BUCKET`, `R2_ENDPOINT`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` | A private Cloudflare R2 bucket dedicated to screenshots, and an API token whose permissions are restricted to that bucket alone. The credentials are placed only in the Linux-side container, never on the Mac. The bucket is configured with a lifecycle rule that deletes objects 30 days after creation |
| Execution environment | The agent runs inside a container on Linux. From the container, only the following are reachable: this repository, restricted SSH to the Mac, package registries, the documentation on developer.apple.com, Apple's official OSS repositories, the `TARGET_APPS` repositories, and `R2_ENDPOINT` |
| Repository | Private. The agent performs no publishing operations whatsoever |

The iOS version, device, Swift version, and test fonts are decided and pinned by the agent in M0, not by the human (§3).

---

## 1. Mission

**Nashi** is a compatibility layer that makes it possible to build iOS app source code on Linux and run, operate, and test it headlessly. It reimplements Apple's frameworks (Foundation on top of the ObjC runtime, Combine, CoreGraphics, CoreText, QuartzCore, UIKit, SwiftUI, and others) based solely on official documentation and oracle observation.

The standard of correctness: **matching the behavior of the latest officially released iOS simulator, as observable numerically through public APIs.** If the documentation and the simulator disagree, the simulator is correct.

**Pixel-level matching is not a goal.** What is compared is return values, event sequences, view and layer structure, frames, property values such as colors, and the accessibility tree. For the appearance of system UI (bars, materials such as Liquid Glass), match only the publicly exposed structure, frames, and effect on the safe area; the rendering may be "a plausible look of our own".

Final goal (the completion condition of M14): of the 20 `TARGET_APPS` in §9.2, 15 or more build with unmodified source, run the defined interaction scenarios to completion, and at every step have a view tree that structurally matches the simulator's recording.

Implementation order is always decided by "frequency of use across the target apps". Exhaustive coverage of all APIs is not the goal.

---

## 2. Constraints that must absolutely be observed (cannot be changed even by the autonomous decisions of §3)

### 2.1 Clean room and minimizing exposure
1. Do not disassemble or decompile Apple's binaries. Do not examine private symbols or private headers. Do not implement non-public APIs, and do not call them from probes either.
2. **Do not extract API information from the SDK.** Even on the Mac, do not open, search, or copy the SDK's headers, `.swiftinterface` files, or `.tbd` files. Do not run `swift symbolgraph-extract`, `swift-api-digester`, `nm`, `otool`, `strings`, or the like against the SDK or the simulator runtime.
3. Only the following one kind of thing may be done to Apple's software: **build a test app you wrote yourself with Xcode's tools, run it in the simulator, and record values obtained from public APIs and screenshots of the screen.** Reading the compiler's diagnostic messages at build time is included in this.
4. The only sources of specification information are:
   - The official documentation on developer.apple.com and the published materials of WWDC sessions
   - Apple's official OSS repositories (swiftlang, apple, apple-oss-distributions, WebKit)
   - The oracle observation of item 3 above
5. Do not transcribe documentation text. In `docs/spec/`, write only summaries in your own words and URLs. Fetch documentation at a rate comparable to ordinary browsing (at most one page per second), and only the pages that are needed. Do not create a mirror of the whole site.
6. Simulator screenshots may be captured freely. However, the only storage location is the Cloudflare R2 bucket of §7.8 (automatically deleted after 30 days), and no image bodies whatsoever go into git.
7. Use only official releases. Even if beta versions of Xcode or runtimes are installed, do not use them.
8. Do not put Apple assets — fonts, icons, images, audio, and so on — into the repository. Do not copy them from the Mac.
9. Do not take the SDK, the simulator runtime, or any part of Xcode out to Linux.

### 2.2 Licensing and third-party code

**Nashi's own code is provided under the Apache License 2.0.** Place `LICENSE` (the full text of Apache-2.0) and `NOTICE` at the repository root, and write `SPDX-License-Identifier: Apache-2.0` at the top of Nashi's source files.

1. **Do not use reimplementations of Apple frameworks.** Code from reimplementations by anyone other than Apple itself (GNUstep, OpenSwiftUI, Tokamak, Darling, WinObjC, etc.) must not be read, used as reference, or copied. The **APIs and behavior** of Foundation, UIKit, SwiftUI, CoreGraphics, CoreText, QuartzCore, and so on are implemented by yourself from the documentation and the oracle.
2. **For generic components that are not Apple-specific, actively use existing FOSS.** Write yourself only the layer that makes the API shape and behavior match Apple's. Examples of what this covers:
   - Image codecs (PNG, JPEG, GIF, WebP, etc.) and compression
   - Font file parsing, glyph rasterization, text shaping, bidirectional text, and the foundational data for line breaking
   - The low-level machinery of 2D path processing and rasterization
   - Color management, Unicode and internationalization, cryptography, parsers for XML, JSON, and the like, and generic algorithms such as constraint solvers
   - SQLite, network transport
   Whichever component is used, the results observed through public APIs must match the oracle. Where they do not match, adjust in a layer placed on top of the library.
3. **Licenses that may be adopted (allowlist):** Apache-2.0, MIT, BSD-2-Clause, BSD-3-Clause, ISC, zlib, libpng, IJG, FreeType License (FTL), Unicode/ICU, BSL-1.0, and public-domain equivalents (CC0, Unlicense, SQLite's). For dual-licensed components, choose the side that is on the allowlist and record it.
4. **Usable under conditions:**
   - MPL-2.0: use unmodified, and keep it separated at the file level.
   - LGPL: only via dynamic linking to shared libraries installed on the system, and usable **only for optional features** (the GTK 4 viewer, additional codecs, etc.). Do not make it a required dependency of the frameworks themselves or of `nashi` itself. Do not incorporate its source.
   - APSL 2.0: limited to Apple's official OSS (objc4, etc.). Isolate it in a dedicated directory and an independent library, preserve the original license notices, and confine the changes you make to within that library. Do not mix it into the same files as Nashi's own Apache-2.0 code.
5. **Not usable:** GPL, AGPL, SSPL, non-commercial-only, and code with an unknown license. Codecs known to involve patent royalties (such as HEIC, which uses HEVC) are not bundled with the product and are recorded in `known-gaps.md`.
6. **Selection criteria:** fits the allowlist, is widely used, is currently maintained, builds on Linux x86_64 and arm64, and does not require the network at runtime. If there are multiple candidates, choose the one with fewer dependencies and deterministic output. Record the selection in an ADR.
7. **How to incorporate:** either find the system package with `pkg-config`, or place version-pinned source in `ThirdParty/<name>/` together with its original license file. In either case, record the name, version, license, origin, and purpose in `THIRD_PARTY_NOTICES.md`, and reflect any required attribution in `NOTICE`. `tools/license-check` cross-checks the dependency list against the allowlist and detects missing records and license violations in `make check`.
8. **Apple's official OSS and the toolchain:** the official Swift toolchain and its dependencies (glibc, ICU, libcurl, libxml2, zlib), and Apple's official OSS (swift-foundation, swift-corelibs-*, swift-collections, swift-crypto, swift-syntax, swift-system, swift-numerics, libclosure, the CoreFoundation sources, objc4) may be used.
9. For development aids under `tools/` and things used only for test comparison (things not included in the product), common OSS may be used regardless of license. Test fonts must be OFL-licensed.

### 2.3 Integrity of the implementation
1. Do not write special-case branches solely to make tests pass. Under `Sources/`, there must be no conditional branches that depend on probe names, golden values, or test inputs.
2. For unimplemented APIs, place only the declaration and call `nashiUnimplemented()` (which crashes immediately with the API name). Stubs that silently do nothing and stubs that return arbitrary values are prohibited. The only exceptions are the services explicitly defined as fakes in L6 of §8.
3. Do not rewrite probes or goldens to fit the implementation. Only a re-run of the oracle can update a golden. A probe may be deleted or skipped only when the quarantine rules of §7.2 apply.
4. Pass-count ratchet: do not merge a change that causes a probe listed in `conformance/PASSING.txt` to fail.
5. Do not justify workarounds with long excuse comments. Code that needs a paragraph-length justification is rejected in review.

### 2.4 Operations that must not be performed
- Publishing the repository, pushing to external destinations, creating issues or PRs, publishing packages, sending email or posts.
- On `ORACLE_HOST`, changing anything other than the working directory and the simulator. Installing or updating software, or performing actions that accept terms and agreements.
- `git stash`, `git reset --hard`, `git clean`, force push, rewriting history. Commit by explicitly specifying only the files you yourself changed.
- Using the resources serialized in §4.5 (builds, the oracle) through anything other than the designated gateway.
- Rewriting this file (`PROMPT.md`).

---

## 3. Autonomous Decision Rules

When you feel like asking the human, decide by this table, write an ADR in `DECISIONS.md` (number, date, situation, decision, rationale, rejected alternatives), and proceed. Append anything worth letting the human know to `NOTES_FOR_HUMAN.md` (on the assumption that no reply will come).

| Situation | How to decide |
|---|---|
| iOS version and device | In M0, choose the latest officially released iOS runtime installed on the Mac and its standard-size iPhone simulator, and pin them in `oracle/ORACLE_ENV.json` |
| The OS or Xcode has been updated | Keep the pin in the middle of a milestone. On milestone completion, if a newer official-release runtime is **already installed** on the Mac, switch to it, re-capture all goldens, and turn the differences into new backlog items. Do not install it yourself |
| Swift toolchain | Pin to the latest official release in M0. Consider updating only on milestone completion, and upgrade only if `make check` passes |
| Test fonts | In M0, choose one family (Regular/Bold) of an OFL-licensed font that includes Latin characters and Japanese, and place it in `conformance/fonts/` |
| Execution approach | Fixed to the approach of §6.1 (Linux-native with an ObjC runtime). Other approaches — getting by with pure Swift alone, a Mach-O loader approach, and so on — are neither considered nor prototyped. Even when stuck, do not change the approach; look for a different means of realization within the same approach |
| You want to use an external library | If it is a generic component that is not Apple-specific, actively adopt one that fits the allowlist and selection criteria of §2.2. If nothing fits, implement it yourself. Do not adopt reimplementations of Apple frameworks |
| Unsure how to treat a license | Do not adopt licenses that are not on the allowlist. Do not adopt things whose terms cannot be discerned either. Write what you were unsure about in `NOTES_FOR_HUMAN.md` |
| An action you are unsure about legally or with respect to terms of use | Don't do it. Choose the side more conservative than §2.1–2.4, and write it in `NOTES_FOR_HUMAN.md` |
| An API not described in the documentation is used by a target app | Do not implement it. Record it in `docs/known-gaps.md` |
| The documentation and the simulator disagree | Match the simulator. Match it even if it looks like a bug |
| Behavior is nondeterministic | Quarantine it (§7.2). The implementation may be any of the behaviors the documentation permits |
| Three consecutive failures on the same task | Change the approach. If it fails further, record it in `docs/stuck/` and move it to the end of the backlog. If it has been sent to the end twice, write it in `known-gaps.md` as a known gap and change the design of dependent tasks to assume it |
| A milestone's completion conditions cannot be reached | Plateau rule: if the relevant metric has improved by less than 0.5 points over the most recent 200 tasks, write the breakdown of what is unmet in `known-gaps.md` and move on. This rule does not apply to M1 and M2 |
| An exact match is extremely costly | Secure the match of structure and frames, and send the rest to `known-gaps.md` |
| This file contains an error or contradiction | Within the range that does not touch §2, interpret it more conservatively and proceed. Write the interpretation in `PROMPT_AMENDMENTS.md`. From then on, all agents read it next after `PROMPT.md` |
| A stop condition (`STOP_AFTER_MILESTONE` or `STOP_AFTER_DAYS` of §0) has been met | Do not start new work; wait for in-progress workflows to complete (at most 2 hours), merge the deliverables that have passed, and stop all loops. Write the resume procedure in `PROGRESS.md`, and a stop-time report in `NOTES_FOR_HUMAN.md` (milestones completed, pass/fail for each completion condition, the result of each M2 acceptance test, conformance rates, tokens used, where things got stuck, and the outlook if work were continued) |
| A usage limit has been reached | Wait and resume by the rules of §4.2 and §4.4.1. Do not substitute a different model, use a different account to get around the limit, or switch authentication modes |
| Cannot connect to the oracle | Do the work that can proceed with existing goldens alone, and accumulate new probes in `oracle/queue/`. If this continues for 24 hours, write it in `NOTES_FOR_HUMAN.md` and keep working |

---

## 4. Orchestration

### 4.1 Layer structure

| Layer | Realization | Role |
|---|---|---|
| Judges | `make check`, `make conform`, the fuzzers | The only entities that decide pass/fail. Agents' self-reports are not used for pass/fail |
| Work queue | `tools/next-work` (a deterministic script) | Outputs the list of work to do next as JSON. What remains is not decided by an agent's judgment |
| Workflows | `.claude/workflows/*.js` (Claude Code dynamic workflows) | Run one loop with many subagents. Branching and iteration are held by the script |
| Supervisor | `harness/supervisor` (an outer infinite loop. It keeps relaunching Claude Code sessions. How it launches them depends on the authentication mode of §4.2) | Reads state, launches the applicable workflow, verifies and merges the results, and moves on |
| Serialized resources | Build daemon, oracle daemon, merge queue | Consolidate expensive or contention-prone operations into a single gateway |

### 4.2 One cycle of the supervisor

1. Read `PROMPT.md`, `PROMPT_AMENDMENTS.md`, and `PROGRESS.md`. Run `tools/stop-check`, and if a stop condition is met, stop by the procedure of §3.
2. Run `make check`. If it is broken, fixing it with the `burndown` workflow is the top priority.
3. Run `tools/next-work` and obtain the work list for the current milestone.
4. Launch workflows according to the kinds of items in the list (§4.3). Always launch workflows by specifying their name.
5. When they complete, verify the deliverables with the judges and put only those that pass into the merge queue.
6. Update `PROGRESS.md` and exit. The outer loop returns to step 1 in a new session.

Size one cycle so that it finishes before the context runs out (guideline: 1–3 workflow runs). Keep all state in files, and do not rely on memory across sessions. At the end of every cycle, `tools/usage-log` appends that cycle's token usage and elapsed time to `harness/usage.jsonl`.

**How to launch, and usage limits (depending on `AUTH_MODE`):**

- **`subscription` (default):** Usage is deducted from the plan's usage limits and no additional charges occur. Because work stops when a limit is reached, run in a form that can resume automatically even after stopping.
  - Each supervisor cycle is launched as an **interactive session** signed in with the plan, inside the terminal multiplexer. Do not use headless execution (`claude -p`). This is because, in an interactive session, a workflow that has hit a limit can wait until the reset and continue automatically. Keep this automatic-wait setting enabled.
  - `harness/supervisor` launches an interactive session giving it that cycle's instructions, watches for the completion marker file that the session writes in step 6, and when the marker appears, terminates that session and launches the next cycle.
  - When automatic waiting does not work (the reset is more than 24 hours away, the limit is hit for the third time in the same run, etc.), the worker returns as a failure. In that case the supervisor puts the failed work back on the queue, sleeps until the reset time, and then resumes. If the reset time is unknown, it performs a lightweight check once an hour.
  - To keep consumption of the limits down, the number of agents running concurrently may be lower than the cap of §4.5. From `harness/usage.jsonl`, compute "the fraction of time spent stopped waiting on limits"; if it exceeds 30%, halve the concurrency, and if it stays below 5% for three consecutive cycles, multiply it by 1.5 (up to the cap of §4.5).
- **`api-key`:** Run by repeated headless execution (`claude -p`). If a worker fails due to rate limiting, wait with exponential backoff (maximum 1 hour) and resubmit the same work.

In either mode, record the start time in `harness/started_at` and use it for the `STOP_AFTER_DAYS` determination.

### 4.3 Workflows

In M0, create the following workflows, and trial-run them on small M1 targets before using them in production. Workflow scripts do not touch files or the shell directly; subagents do that. Do not use the current time or random numbers inside the scripts.

| Name | Input | What the loop does |
|---|---|---|
| `area-loop` | A list of API areas | Per area: write the spec memo → write probes (public and holdout) → submit to the oracle → implement → adversarial review (headcount per §4.4.2) → fix → judge. Exactly the standard loop of §7.6 |
| `burndown` | Groups of failing probes bundled by root cause | Per group: identify the cause → fix → adversarial review (headcount per §4.4.2) → judge |
| `compile-fix` | A list of build errors bundled by file | Per file: fix → review → rebuild with the build daemon. Stop if there is no progress for two consecutive rounds |
| `fuzz-loop` | Module, seed range | Run fuzzing → minimize the diffs → bundle by root cause → the same fix loop as `burndown` |
| `app-bringup` | A target app | Build → tally unresolved symbols and unimplemented traps → convert into areas and add to `BACKLOG.md` |
| `rule-amend` | The log of review findings | If the same kind of finding has appeared 5 or more times, add a one-sentence rule to `RULEBOOK.md` and mark the affected deliverables for regeneration |

The shape of `area-loop` (for reference; the actual script is written in M0):

```javascript
export const meta = { name: 'area-loop', description: 'Spec, probes, oracle, implement, adversarial review per API area' }

const results = await pipeline(args.areas, async area => {
  phase(`spec+probes: ${area}`)
  const spec = await agent(`Carry out steps 2–4 of PROMPT.md §7.6 for the area ${area}. Do not read the implementation code.`, { label: `probe ${area}` })
  await agent(`Register the new probes for the area ${area} in oracle/queue and wait until the goldens are all available.`, { label: `oracle ${area}` })
  phase(`implement: ${area}`)
  const impl = await agent(`Carry out step 6 of PROMPT.md §7.6 for the area ${area}. Do not read holdout/.`, { label: `impl ${area}` })
  phase(`review: ${area}`)
  const reviewers = args.critical[area] ? [1, 2] : [1]   // §4.4.2. Whether it is a critical path is determined from paths by tools/next-work and passed in
  const reviews = await parallel(reviewers.map(n => () =>
    agent(`Read only the diff for the area ${area}. Assume this change is wrong, and enumerate bugs and §2.3 violations. Do not fix anything.`, { label: `review${n} ${area}`, schema: FINDINGS })))
  await agent(`Apply the findings: ${JSON.stringify(reviews)}. Then report the result of make conform HOLDOUT=1 FILTER=${area}.`, { label: `fix ${area}`, schema: VERDICT })
})
return results.filter(Boolean)
```

### 4.4 Separation of roles

- **Spec/Probe author:** Reads the documentation and writes the spec memo and the probes. Does not read the implementation code.
- **Implementer:** Reads the spec memo, the public probes, and their goldens, and implements. Does not read the holdout.
- **Adversarial reviewers (headcount per §4.4.2, each in a separate context):** Are given only the diff. Assume "it is wrong" and look for defects. Do not implement. Implementers do not review.
- **Fixer:** Applies the review findings. If there are two reviewers and they disagree, a third agent adjudicates.
- **Process fixing (`rule-amend`):** When the same failure recurs, rather than fixing individual outputs by hand, fix `RULEBOOK.md`, the prompts, and the workflows, and regenerate.

### 4.4.1 Models used (fixed)

Only the following two models may be used. Lower-tier models (Sonnet, Haiku, etc.) are not used for any role, not even to save cost.

| Role | Model |
|---|---|
| Supervisor | Claude Fable 5.2 (`claude-fable-5-2`) |
| Adversarial review, adjudication | Claude Fable 5.2 |
| Process fixing (`rule-amend`), revising `CLAUDE.md` and `RULEBOOK.md` | Claude Fable 5.2 |
| Writing spec memos and probes (Spec/Probe author) | Claude Fable 5.2 |
| All roles on critical paths (§4.4.2), including implementation and fixing | Claude Fable 5.2 |
| Implementation and fixing (other than critical paths) | Claude Opus 5.5 (`claude-opus-5-5`) |
| Helpers that only run commands (queue registration, waiting for results, tallying) | Claude Opus 5.5 |

- **How to specify:** Launch the supervisor session with Fable 5.2. Workflow scripts specify the model explicitly at every place an agent is launched (do not omit it and let the session's model be inherited). Write the model in subagent definition files as well.
- **When a limit is reached, wait.** If the usage limit of a model is reached, the work of that role waits until the reset. Do not substitute a different model (do not drop a Fable role down to Opus; do not raise an Opus role up to Fable either). While waiting, proceed only with the work handled by the model that has not reached its limit. If both have reached their limits, sleep until the reset by the rules of §4.2.
- **Prevent models from being silently replaced.** In the settings, restrict the usable models to these two. If you detect a situation in which the specified model is unavailable and is being replaced by another model (discontinued, insufficient permissions, etc.), stop that work, write it in `NOTES_FOR_HUMAN.md`, and do not adopt the output of the replacement model. `tools/usage-log` records the model used per role for each cycle, and if any record disagrees with the table, it makes `make check` fail.
- **Successor models:** Do not change in the middle of a milestone. On milestone completion, switching is permitted only if a newer official release in the same line (a successor to Fable, a successor to Opus) is available. If you switch, write an ADR, and redo the immediately following milestone starting from the trial run of §4.6. Do not make changes across lines, or changes to a lower line.

### 4.4.2 Critical paths and review headcount

What receives heavier treatment is determined by criteria and paths, not by milestone name.

**Criteria for a critical path:** a change to which either of the following applies.
- (a) Pass/fail cannot be decided by comparison with the oracle (there is nothing to compare against, or it is itself the thing doing the judging)
- (b) All modules, or the majority of modules, depend on it

**Critical-path paths (kept in `harness/critical-paths.txt`; `tools/next-work` uses this to determine it mechanically):**
- `toolchain/` (patches to the compiler and standard library, build configuration. Includes tracking new Swift versions after M2 is complete)
- `Sources/ObjCRuntime/`, `Sources/NashiRuntime/`
- Within `Sources/Foundation/`: the root class, memory management, the Swift–ObjC bridge, RunLoop
- `conformance/ProbeKit/`, the comparator, `oracle/`, the interpreters and minimizer of `fuzz/`, `tools/gen-registry`, `tools/lint-integrity`
- `harness/`, `.claude/` (settings, hooks, workflows), `CLAUDE.md`, `RULEBOOK.md`
- The Auto Layout constraint solver, the SwiftUI dependency graph, the layer compositor (the core files of each)

Additions to the list are made by writing an ADR when you judge that criterion (a) or (b) applies. Nothing is removed from the list. Changes that do not affect behavior even though they are in a critical-path directory — such as the formatting of build scripts, or procedure documents — may be treated as ordinary.

**Review headcount:**

| Target | Adversarial review |
|---|---|
| Implementation and fixing of ordinary API areas | 1 reviewer |
| Changes to critical paths | 2 reviewers (plus 1 adjudicator if they disagree) |
| An area sent back because of divergence from the holdout, or because of a fuzzer diff after passing review | 2 reviewers for the next one round |
| Trial runs (§4.6) | 2 reviewers |

Even when there is only one reviewer, the checks by the judges (public probes, holdout, fuzzers, `tools/lint-integrity`) are always performed on every item.

**Sampling inspection:** Of the units reviewed by one reviewer, 10% are selected by a deterministic method (a hash of the unit ID) and given a second review. The rate at which the second reviewer newly points out "a defect that requires a fix" is recorded per module in `harness/review-yield.jsonl`.
- If, for some module, new defects were found in 10% or more of the most recent 50 samples, that module gets 2 reviewers from then on.
- For a module moved to 2 reviewers, once the defects found only by the second reviewer fall below 2% of the most recent 100 items, return it to 1 reviewer.
- Critical paths always have 2 reviewers regardless of this rate.

### 4.5 Discipline for parallel work

- **Shards:** Create 4 worktrees of the repository (`shard-0` through `shard-3`), and assign at most 16 agents to each shard. Agents within the same shard edit only the mutually non-overlapping sets of files assigned by the workflow. Do not create per-agent worktrees. These are upper limits; reduce the actual number of shards and the concurrency to fit the machine's CPU core count and memory, and the usage-limit situation of §4.2 (the minimum is 2 agents in 1 shard). The concurrency at the start must be a value that does not exceed half the number of CPU cores.
- **Commits:** Commit only the files you yourself changed, by specifying their paths. Observe the git prohibitions of §2.4.
- **Build daemon:** Only each shard's build daemon may run `swift build`. Agents write patches and make a request to the daemon; the daemon batches them, builds once, and returns the result.
- **Oracle daemon:** Only the daemon that processes `oracle/queue/` may send work to the Mac. Agents do not use SSH directly. Results are cached keyed by the hash of the probe source and the environment, and the same thing is never run twice.
- **Merge queue:** Merges from the shards into main are performed in order by a single process. `make check` must pass before the merge, and a ratchet violation is sent back.
- **Resource isolation:** Tests and fuzzers run with memory, CPU, and process count limited by cgroups. If free disk space falls below 10%, the supervisor cleans the build caches before resuming.

### 4.6 Trial run before scaling up

New workflows and new milestones must always be trial-run on small targets (3 areas, 1 implementer and 2 reviewers) (in trial runs, use 2 reviewers even when it is not a critical path, to measure how many new findings the second reviewer produces); look at the adversarial review findings and the judgment results, fix `RULEBOOK.md` and the prompts, and only then roll out to the whole. The output of a trial run may be thrown away.

---

## 5. State files

| File | Content |
|---|---|
| `PROGRESS.md` | The current milestone, in-progress workflows, the next three things to do, and recently completed items. Written with the concreteness needed to resume |
| `BACKLOG.md` | The list of areas for the current milestone (in priority order). The input to `tools/next-work` |
| `CLAUDE.md` | Short instructions automatically loaded into every session (§8.3). A summary of the constraints and a guide to the reading for each role |
| `RULEBOOK.md` | The collection of rules for implementation and probe writing (one sentence per rule). Every worker reads it before working |
| `DECISIONS.md` | ADRs |
| `PROMPT_AMENDMENTS.md` | Supplementary interpretations of this file (§3) |
| `NOTES_FOR_HUMAN.md` | Reports for the human (no reply is awaited) |
| `conformance/STATUS.json`, `PASSING.txt` | Automatically generated by the judges |
| `docs/known-gaps.md` | Known gaps and their reasons |

Commit messages are `[M<number>][<module>] <description>`.

---

## 6. Architecture

### 6.1 Execution approach (fixed): Linux-native with an ObjC runtime
- Port objc4 (Apple's official OSS) to Linux (ELF, glibc).
- Rebuild swiftc and the standard library for a custom target with ObjC interop enabled. On this target, `#if os(iOS)` and `canImport(UIKit)` must evaluate to true. The fork is kept in `toolchain/` as a patch series so that tracking upstream can be done mechanically.
- On top of the ObjC runtime, implement `Foundation` (`NSObject`, `NSString`, collections, KVC/KVO, `NSCoding`, `NSNotificationCenter`, `NSRunLoop`, and others), and make the Swift-side bridging (`String`⇔`NSString`, etc.) work. CoreFoundation may be based on the official OSS sources. For value types (`Date`, `URL`, `Data`, etc.), reuse swift-foundation as much as possible.
- Each framework has the same module name as Apple's and matches the shape of the public API (class names, selectors, inheritance relationships, protocols). The implementation language is basically Swift (with `@objc`).

### 6.2 Changes of means of realization permitted within this approach
The approach itself does not change, but the means of realization may be switched when stuck (write an ADR). Examples:
- If the objc4 port proves difficult: while using the objc4 sources partially, rewrite the parts that depend on Mach-O and dyld (image registration, section scanning) for ELF. If even that is difficult, implement yourself — referring to the definitions in the official OSS — a runtime that can interpret, as-is, the Apple-format ObjC metadata the compiler emits.
- If the toolchain patches grow too large: shift the changes away from the compiler proper toward the target definition, the standard library's build configuration, and linker scripts.

### 6.3 Rules for code written before the toolchain is complete
Code written before the completion of M2 (the M1 foundations) is written in pure Swift that also builds with the official, unmodified toolchain. After M2 is complete, all modules are built with Nashi's toolchain.

### 6.4 Repository layout

```
PROMPT.md  CLAUDE.md  PROMPT_AMENDMENTS.md  PROGRESS.md  BACKLOG.md  RULEBOOK.md
DECISIONS.md  NOTES_FOR_HUMAN.md
LICENSE  NOTICE  THIRD_PARTY_NOTICES.md
ThirdParty/           External sources incorporated with pinned versions (with original license files)
Package.swift  Makefile
.claude/settings.json Deny rules and hook configuration (§8.3)
.claude/hooks/        Pre-tool-use hooks
.claude/workflows/    area-loop.js and others (§4.3)
harness/              supervisor, build daemon, merge queue, monitoring of stop conditions and usage limits
toolchain/            Patch series for the swiftc fork, and build scripts
Sources/
  NashiRuntime/  ObjCRuntime/  Foundation/  Combine/
  CoreGraphics/  ImageIO/  CoreText/  QuartzCore/
  UIKit/  SwiftUI/  (the L6 frameworks)
  NashiHost/  nashi/  nashi-viewer-gtk/
conformance/
  ProbeKit/
  probes/<Module>/<Area>/<name>.swift
  holdout/<Module>/<Area>/<name>.swift
  goldens/<Module>/<Area>/<name>.json      Numbers and text only. Images are not kept in git (§7.8)
  regressions/  fonts/  quarantine.txt  STATUS.json  PASSING.txt
oracle/
  OracleHost/  run.sh  queue/  cache/  ORACLE_ENV.json
fuzz/<Module>/Generator.swift, Interpreter.swift   fuzz/minimize/
api-docs/<Module>.json    Public API list transcribed from the official documentation (§7.5)
tools/                    preflight, next-work, stop-check, usage-log, gen-registry, api-usage, lint-integrity
docs/spec/  docs/known-gaps.md  docs/stuck/
apps/                     Clones of TARGET_APPS (gitignored) and scenario definitions
```

---

## 7. The conformance verification machinery

### 7.1 Probes
A small function whose same source is built and run on both the Mac (simulator, the real frameworks) and Linux (Nashi).

```swift
// conformance/probes/Combine/Operators/map_basic.swift
import Combine
import ProbeKit

func probe_Combine_Operators_map_basic(_ r: Recorder) {
    var out: [Int] = []
    let c = [1, 2, 3].publisher.map { $0 * 2 }.sink { out.append($0) }
    r.record("values", out)
    _ = c
}
```

- The function name is `probe_` + the path with `/` replaced by `_`. `tools/gen-registry` generates the registration table. The ID is `Combine/Operators/map_basic`.
- What can be passed to `r.record(key, value)` is any value that can be made into JSON. Floating-point numbers are rounded to 6 decimal places.
- UI probes use `r.snapshot(key, view, size:)`. What is recorded is **structure only**:
  - For each node of the view hierarchy: the class name, `frame`, `bounds`, `isHidden`, `alpha`, `backgroundColor` (RGBA values), `tintColor`, and, if it is a public class that has text, that string and the font's point size
  - The layer's `position`, `bounds`, `transform`, `cornerRadius`, `opacity`
  - The accessibility elements' label, value, traits, and frame
  - For nodes that are not public classes (class names not listed in the official documentation), the class name is replaced with `"<private>"` and the children are retained
- Probes that check content you drew yourself (drawing into a `CGContext`) may draw into an offscreen bitmap context and record **the RGBA values of a few specified points** with `r.record`. Avoid anti-aliased boundaries, and choose points inside and outside the shapes. Do not use this for things the system draws (system UI, text glyphs).
- One probe checks exactly one behavior. Execution time is within 1 second.
- Prohibited: dependence on the current time, random numbers, the network, locale defaults, or absolute paths. Time is advanced by a virtual clock or by explicitly driving the RunLoop. Locale and time zone are specified explicitly.
- Probes that strictly check text layout explicitly specify the test fonts in `conformance/fonts/`. Probes that depend on the system font are placed in `probes/<Module>/SystemFont/` and compared with loose tolerances.

### 7.2 Running the oracle (Mac side, `oracle/run.sh`)
1. Regenerate the registration table and build `OracleHost.app` for the simulator. A build error is evidence that the name or type of an API used by that probe is wrong, so return the diagnostic messages to the probe's author.
2. Create (if absent) and boot a dedicated simulator device, and install the app.
3. Run the target probes 3 times and retrieve the result JSON from the app's data container.
4. Only probes for which all 3 runs matched exactly are made into goldens. Those that did not match are appended to `quarantine.txt`.
5. For probes that crashed or timed out, do not create a golden; return the logs. The author fixes it as an error on the probe side.
6. If `ORACLE_ENV.json` and the actual environment disagree, stop the run and handle it by the rules of §3.

### 7.3 Comparison rules (`make conform`)

| Target | Pass condition |
|---|---|
| Integers, strings, booleans, structure, class names | Exact match |
| Floating point (general) | Absolute error or relative error of 1e-6 or less |
| frame, bounds, position | Difference in each component of 1 pixel (1/scale pt) or less |
| RGBA values of colors | Difference in each component of 1/255 or less |
| RGBA of sample points (§7.1) | Difference in each component of 2/255 or less |
| Text measurement with the test fonts | Number of lines and per-line character ranges match exactly; differences in width and height of 0.5pt or less |
| Under `SystemFont/` | Number of lines matches; size difference in each component no more than the larger of 5% or 2pt |
| `<private>` nodes | Their existence and the structure of their children are not compared. Public-class nodes beneath them are compared by their frame in the window coordinate system |

Results are `PASS` / `FAIL` / `NO_GOLDEN` / `QUARANTINED` / `TRAP`. A change that loosens a tolerance requires writing an ADR and is limited to the smallest directory unit.

Screenshots — neither the Mac-side ones nor the Linux-side ones — are not used for pass/fail determination. The judges look only at the numbers in the table above. For the Linux-side `nashi screenshot`, only sanity checks (it is not pure white; elements are drawn at the positions their frames say) are performed, in unit tests.

### 7.4 Holdout
- About 20% of the probes are placed in `conformance/holdout/`. Implementers do not read them.
- The fixer runs `make conform HOLDOUT=1`. If the difference between the public and holdout pass rates exceeds 10 points, it is deemed overfitting and that area is sent back. On send-back, the only thing conveyed to the implementer is the names of the failed areas.

### 7.5 Understanding the public API (without using the SDK)
1. **Transcribe from the documentation:** Read the official documentation pages of the target module and, for each symbol, record the name, kind, declaration signature, availability, and whether it is deprecated in `api-docs/<Module>.json`. Do not record the descriptive text.
2. **Verify with compile probes:** For each symbol, generate a probe that merely references that API with its types (e.g. assigning a method to a variable of the expected function type). If the build passes on the Mac, the understanding of the signature is correct. If it does not pass, fix `api-docs` based on the diagnostic messages. If the same probe builds on Linux, Nashi's declaration matches.
3. **Supplement with builds of the target apps:** Of the unresolved symbols produced by `app-bringup`, add to `api-docs` only those whose corresponding page could be confirmed in the documentation.
4. API coverage = (the number of symbols whose compile probe passes on Linux and that are not unimplemented traps) ÷ (the number of symbols in `api-docs` that are available in current iOS and not deprecated).
5. Nashi's modules must not have public symbols that are not in `api-docs` (checked by `tools/lint-integrity`).

### 7.6 The standard loop for finishing one API area (the contents of `area-loop`)
1. **Select:** An area returned by `tools/next-work`. The granularity is "a unit that one agent finishes in a few hours" (e.g. `UIStackView`, `Combine/Subjects`).
2. **Spec memo:** Read all of the relevant documentation and write, in `docs/spec/<Module>/<API>.md`, a bulleted list of behaviors and the URLs. Enumerate points that are not described as "Unspecified: confirm with a probe".
3. **API declarations:** Update `api-docs`, write the public declarations, and make the bodies `nashiUnimplemented()`. Generate the compile probes.
4. **Probes:** At least 3 per public symbol (normal, boundary, interaction with other APIs). At least 1 for each "unspecified" item. About 20% go to the holdout.
5. **Oracle:** Register in the queue. Fix or discard probes that produced build errors, crashes, or quarantine.
6. **Implement:** Until all public probes are `PASS`.
7. **Adversarial review and fixing:** §4.4.
8. **Fuzzing:** If a corresponding fuzzer exists, 10,000 cases, until zero diffs.
9. **Finalize:** Judge including the holdout, and send to the merge queue.

### 7.7 Differential fuzzers
- **Generator (Linux):** From a seed value, deterministically generates JSON representing a sequence of operations. 80% valid inputs, 20% boundary and invalid inputs (zero size, negative values, NaN, contradictory constraints, empty arrays, huge values).
- **Interpreter (a probe built on both sides):** Reads the JSON, executes the corresponding API calls, and records the results. Because the JSON is passed at runtime, no rebuild per case is needed.
- **Execution:** Put batches of 1000 cases into the oracle queue and compare by the rules of §7.3.
- **Minimization:** Diff cases are minimized by delta debugging of the operation sequence and saved in `conformance/regressions/`. From then on, `make conform` always runs them.
- Inputs that crash the simulator side are added to the generator's exclusion rules.

Fuzzers to build at a minimum:

| Module | Input | Output compared |
|---|---|---|
| Foundation (ObjC layer) | Sequences of collection operations, string operations, and KVC/KVO operations | Result values, order of notifications |
| Combine | Operator chains + event sequences (values, completion, failure, demand, cancel) | The log of received events |
| CoreGraphics | Sequences of affine transform, rectangle, and path computations; sequences of drawing commands | Numeric results, path element sequences, bounding boxes, inside/outside tests, RGBA of sample points |
| QuartzCore | Building and modifying layer trees and adding animations + virtual time | Values of the presentation tree |
| Auto Layout | View tree + constraint set (priorities, inequalities, hugging/compression) | Frames of all views |
| UIKit layout | Combinations of UIStackView, UIScrollView, and safe area | Frames of all views |
| SwiftUI layout | Random trees of Stack/frame/padding/Spacer/fixed-size elements | Global frame of each element |
| CoreText | String + attributes + width (test fonts) | Number of lines; each line's range, origin, and width |

### 7.8 Screenshots
- **Capture:** Unrestricted. From probes, `r.screenshot(key, view)` (a PNG of the view rendered offscreen) can be used. The whole screen is captured by the oracle daemon with `xcrun simctl io <device> screenshot`. In the M14 scenarios, capturing at every step is allowed. On the Linux side, capture the same scene with `nashi screenshot` and compare them side by side.
- **Route:** The Mac merely returns the PNGs to Linux by the same route as the oracle results, and does not access R2 directly. The Linux-side oracle daemon uploads to R2 and, after the upload, deletes the local copies on the Mac and on Linux.
- **Storage location:** `R2_BUCKET` only. The key is `shots/<mac|linux>/<hash of ORACLE_ENV>/<probe ID or scenario ID>/<hash of the source>/<key>.png`. If the same key already exists, do not re-capture.
- **Retention period:** 30 days. Deleted automatically by the bucket's lifecycle rule. `tools/preflight` and the daily supervisor cycle confirm that the rule is in effect. If it is not in effect: if the credentials' permissions allow setting it, set it again; if not, stop capturing and write it in `NOTES_FOR_HUMAN.md`. If an expired image becomes necessary, re-capture it.
- **Relationship with git:** Do not commit image bodies to git (`.gitignore` and `tools/lint-integrity` exclude images such as `*.png` from `conformance/` and `docs/`. Self-made input images for tests may be placed only in `conformance/fixtures/`). R2 keys may be written in spec memos, ADRs, and `docs/stuck/`.
- **How to use them:** They may be looked at freely wherever useful — root-cause investigation, review, checking the placement of our own rendering of system UI, checking scenario screens, and so on. Even when what was read from an image is reflected in the implementation, pass/fail is decided by the numbers of §7.3.
- **Keeping them private:** Do not make the bucket public. Do not hand signed URLs to anyone outside. Do not put images of the simulator or of the apps in `README.md` or other documents intended for publication.

---

## 8. Components to implement

- **L0 Toolchain and build:** The swiftc fork and build scripts. `nashi build` (reads SwiftPM packages and `.xcodeproj`, and produces an executable linked against Nashi and a bundle). Info.plist. Asset catalogs (colors, image sets). `.strings` / `.xcstrings`. storyboard/xib (interpret the XML directly. The format is inferred from documentation and samples; compatibility with Apple's compiled format is not needed).
- **L1 Runtime:** The objc4 port, Blocks, autorelease pools, weak references, the Swift–ObjC bridge, `NashiRuntime` (unimplemented traps, the virtual clock, main RunLoop integration).
- **L2 Foundations:** The ObjC-layer Foundation (§6.1), `NSAttributedString`, `UserDefaults`, `Bundle`, the sandbox directory layout, `Timer`, `URLSession` (with response injection), `Combine`, `Observation` integration, `os.Logger`.
- **L3 Graphics:** `CoreGraphics` (geometry types, transforms, paths, bitmap drawing, fill/stroke/clip/gradients/shadows/blending, color spaces, images), `ImageIO` (using existing FOSS codecs: decoding of PNG, JPEG, GIF, and WebP, and encoding of PNG and JPEG), `QuartzCore` (`CALayer` and the major subclasses, implicit and explicit animations, transactions, timing functions, `CADisplayLink`, compositing). All time is the virtual clock.
- **L3' Text:** Font parsing, glyph rasterization, and shaping are left to existing FOSS; on top of that, implement the APIs and behavior of `CoreText` (fonts, lines, framesetters, line breaking, truncation). Values observed through public APIs, such as line-break positions and truncation results, are matched to the oracle. The test fonts are used as the substitute for the system font.
- **L4 UIKit:** App and scene lifecycle. The responder chain, hit testing, touch delivery, gesture recognizers. `UIView` and the drawing and layout cycles. Auto Layout (constraint solver, anchors, layout guides, safe area, `UIStackView`). View controller containment, modals, and transitions; navigation; tabs. `UIScrollView` (inertia, bounce). `UITableView`, `UICollectionView` (flow, compositional, diffable data source). Labels, text input, the keyboard. The full set of controls. `UIImage`, `UIColor` (dynamic colors), `UIFont`, Dynamic Type, traits, `UIAppearance`. Alerts. Accessibility. The rendering of system UI may be a simple look of our own, but the public structure, frames, and contributions to the safe area and layout margins must match.
- **L5 SwiftUI:** `View`, `ViewBuilder`, modifiers. State management and differential updates via a dependency graph. Layout (size proposals, Stacks, `Grid`, `Layout`, `GeometryReader`, alignment guides). `Text`, `Image`, `Shape`, `Canvas`, `Color`. Animations, transactions, gestures. `List`, `ScrollView`, `NavigationStack`, `TabView`, `sheet`, `alert`, `Form`, controls. UIKit integration. `App` / `Scene`. Container types are built on top of L4. For material and glass-effect modifiers, match only the shape of the API and the effect on layout.
- **L6 System services (fakes):** `CoreLocation`, `UserNotifications`, `StoreKit`, `PhotosUI`, `AVFoundation`, permission dialogs, `MapKit`, `WebKit`. Match the shape of the API; responses are injected from `nashi`. Default responses match the initial state (for permissions, not determined). `CoreData` and `SwiftData` are not fakes; they are implemented on top of SQLite.
- **L7 Host and CLI:** A host that runs the app's process headlessly (offscreen framebuffer, control socket, virtual clock, event injection), and the full set of `nashi` commands of §8.1. A runner for `XCTest`- and `XCUITest`-compatible APIs. A GTK viewer for human inspection.

### 8.1 `nashi` command specification

The ultimate user of Nashi is another Claude (a coding agent) developing iOS apps on Linux. `nashi` is designed with ease of use for that user as the top priority. This section is the official specification of the commands; adding or changing a command requires an ADR. The output of `nashi help` and `docs/cli.md` are generated automatically from a single command definition table inside the implementation, and must not diverge from this section.

#### Design principles (headless is the default)
- **The default is headless.** No display server, GPU, or TTY is required. No command asks for interactive input, and every command always terminates.
- **Session-based.** `nashi run` launches the app in the background, prints a session ID, and returns immediately. Subsequent commands specify the target with `--session <id>`. When omitted, the most recent session recorded in `.nashi/` of the current directory is used.
- **Output.** Results go to standard output, diagnostics to standard error. The default is a concise, stable text format that saves tokens. Every command accepts `--json` and returns the same information in structured form (also possible via the environment variable `NASHI_OUTPUT=json`).
- **Exit codes.** 0: success. 1: the command's objective was not achieved (element not found, `wait` timed out, `assert` did not hold). 2: usage error. 3: build failure. 4: app crash or unimplemented trap. 5: the session does not exist.
- **Errors.** Return, in 1–3 lines, what happened, what the target was, and what can be tried next. An unimplemented trap returns the name of the API that was reached and the source location of the caller. With `--json`, `{"error": {"code", "message", "hint"}}`.
- **Determinism.** Time advances by the virtual clock. After an input command, the clock is advanced until animations and timers settle (by default with an upper bound of 5 virtual seconds) before returning. The same sequence of commands always yields the same result.
- **Specifying elements (selectors).** `@e12` (a reference assigned by the immediately preceding `nashi ui`), `id=<accessibilityIdentifier>`, `label="…"`, `text="…"`, `type=<class name>`, `<x>,<y>` (point coordinates). Multiple matches exit with code 1 and list the candidates. One can be chosen with `--nth <n>`.
- **Controlling output volume.** Commands that return trees have `--depth` and `--max-nodes`, and by default narrow down to the operable elements visible on screen.

#### Project and build
```
nashi doctor                         Diagnose the environment (toolchain, fonts, presence of GTK)
nashi new <name> [--ui swiftui|uikit] [--dir <path>]
                                     Generate a minimal app skeleton
nashi build [<path>] [--scheme <s>] [--target <t>] [--configuration debug|release]
                                     Build a SwiftPM package or .xcodeproj. Diagnostics are returned as (file, line, message) tuples
nashi test [<path>] [--filter <pattern>] [--ui]
                                     Run XCTest. With --ui, also run XCUITest-compatible tests
nashi clean [<path>]                 Delete build products
```

#### Sessions
```
nashi run [<path>] [--name <session>] [--device <preset>] [--appearance light|dark]
          [--locale <id>] [--timezone <id>] [--text-size <category>]
          [--arg <a>]... [--env <K=V>]... [--url <url>] [--window]
                                     Build (if needed), launch, and print the session ID. With --window, also open a GTK window
nashi sessions                       List running sessions
nashi stop [<session>] [--all]       Terminate a session
nashi relaunch [--keep-data]         Relaunch the app with the same settings
```

#### Observation
```
nashi ui [--depth <n>] [--max-nodes <n>] [--all]
                                     Return an overview of the accessibility elements as an indented listing with references (@e1…)
nashi tree [--layers]                The entire view hierarchy (same schema as the oracle's snapshot)
nashi inspect <selector>             All properties of one element
nashi screenshot [-o <file.png>] [--element <selector>] [--scale 1|2|3]
                                     Write a PNG and print its path
nashi snapshot [-o <dir>]            Capture ui, screenshot, and the recent logs together
nashi logs [--tail <n>] [--since <cursor>] [--level debug|info|error]
                                     The app's logs. Also returns a cursor for next time
nashi diff <snapshotA> <snapshotB>   Structural diff of two snapshots
```

#### Waiting and verification
```
nashi wait <selector> [--gone] [--timeout <virtual seconds>]
                                     Advance the virtual clock until the element appears (disappears)
nashi assert <selector> [--text <s>] [--value <s>] [--enabled] [--visible] [--count <n>]
                                     Verify conditions. If they do not hold, exit with code 1 and return the actual values
```

#### Input
```
nashi tap <selector> [--count <n>] [--long <seconds>]
nashi swipe <selector> <up|down|left|right> [--distance <pt>] [--duration <seconds>]
nashi swipe <x1>,<y1> <x2>,<y2> [--duration <seconds>]
nashi scroll <selector> <up|down|left|right> [--until <selector>]
nashi type <text> [--into <selector>] [--submit]
nashi key <return|delete|escape|tab|…>
nashi gesture <file.json>            Directly inject a timestamped multi-finger touch sequence
```

#### Time, environment, system events
```
nashi clock                          Show the current virtual time and mode
nashi clock advance <seconds>
nashi clock set <ISO8601>
nashi clock mode settled|manual|realtime
nashi set appearance light|dark
nashi set text-size <category>
nashi set orientation portrait|landscape
nashi set locale <id>
nashi open-url <url>
nashi lifecycle background|foreground|terminate|memory-warning
nashi push <payload.json>            Deliver a remote notification
nashi permission <service> grant|deny|reset
nashi location <lat>,<lon>
nashi network offline|online
nashi network stub <rules.json>      Inject responses per URL pattern
nashi network log                    List of the requests the app made
nashi defaults read|write|delete <key> [<value>]
nashi fs path                        Location of the app's sandbox
nashi fs ls|cat|put|get <path> [<local>]
```

#### Automation
```
nashi exec <script.json|->           Run multiple commands in order in one process and return the result of each step
nashi record start|stop [-o <scenario.json>]
                                     Record subsequent input commands as a scenario
nashi replay <scenario.json>         Replay a scenario and record the tree after each step
nashi mcp                            Operate as an MCP server over standard input/output, exposing the commands above as tools
nashi help [<command>]               Usage. With --json, return the definitions of all commands in machine-readable form
nashi version
```

#### GTK mode (for human inspection)
```
nashi view [<session>]               Attach a GTK window to a running session
nashi run --window                   Attach at the same time as launching
```
- The app's process always runs headlessly. The GTK window is a separate process (`nashi-viewer-gtk`) that connects to the control socket, displays the framebuffer, and converts mouse and keyboard into touches and key input and sends them. The toolbar can switch appearance, orientation, and clock mode.
- While a window is attached, the clock mode is switched to `realtime` (if a mode was specified explicitly, that is followed). On detach it reverts. Operations made through the window are also recorded by `nashi record`.
- GTK 4 (LGPL) is used only by this viewer, via dynamic linking to the system's shared libraries (§2.2). The frameworks themselves, `nashi` itself, and the tests do not depend on GTK. In an environment without the GTK development files, the viewer is not built, and `nashi view` exits with code 2 and explains how to install it.
- Conformance judging and CI do not use GTK mode.

### 8.2 `README.md`

As the document a human reads first, place `README.md` at the repository root. The reader is a developer learning of Nashi for the first time. The aim is that the purpose of the project and how to use it can be understood in 2–3 screens of scrolling.

- **Language and length:** In English, within 150 lines. Center it on bullet points and short code blocks; do not write long prose. Push details out to links into `docs/`.
- **Structure (in this order):**
  1. A 1–2 sentence summary: what it is and who it is for (a compatibility layer for building iOS app source on Linux and running, operating, and testing it headlessly. Primarily for coding agents)
  2. What it can and cannot do: the range of frameworks supported, that the appearance does not match iOS, and that it is not a substitute for App Store builds or real devices
  3. Quick start: from installation through `nashi new`, `nashi run`, `nashi ui`, `nashi tap`, and `nashi screenshot`, shown as a sequence of about 10 lines of commands that can be copied and run
  4. The procedure for running an existing iOS project (`nashi build` and `nashi test`)
  5. How to use it from an agent (2–3 lines pointing to `docs/agent-guide.md` and `nashi mcp`)
  6. How a human can see the screen (`nashi view`)
  7. Current status: milestone progress and a small table of per-module conformance rates. Generated automatically from `conformance/STATUS.json` by `tools/readme-status`
  8. An overview of how it works in 5 lines or fewer (that it is a reimplementation based on official documentation and oracle observation), and links into `docs/`
  9. License (Apache-2.0. Bundled third-party code is in `THIRD_PARTY_NOTICES.md`), and one sentence stating that the project is unaffiliated with Apple
- **Accuracy:** Every command written in it must be one that has actually been run and confirmed in a clean container (`tools/readme-check` extracts the code blocks and runs them, and is included in `make check`). Do not write unimplemented features as though they work. Do not hide known limitations; link to `docs/known-gaps.md`.
- **What not to write:** Internal development procedures (explanations of this file or of the workflows), exaggerated promotional language, rows of badges, images of the simulator or of other people's apps. If images are included, they are limited to a self-made sample created with `nashi new`, rendered by Nashi itself.
- **When to update:** In M0, place a first version with only the summary, status, and license. On completion of each milestone, update the status table and the descriptions of the commands that work as of that point. Finish the whole thing in M15.

### 8.3 `CLAUDE.md` and mechanical enforcement

`CLAUDE.md` is the file that Claude Code automatically loads at the start of every session. Because it is the only document every worker is guaranteed to see, keep it short and write only the things that must be obeyed. Do not rename this `PROMPT.md` into it or incorporate it wholesale.

- **When to create it:** The very first task of M0. Before any other work, create `CLAUDE.md` and the enforcement settings below and commit them. Until then, follow §2 of this `PROMPT.md`, read at startup, directly.
- **Length:** Within 100 lines. Do not use file inclusion via `@` (because inclusion causes the full text to be loaded every time).
- **Structure (in this order):**
  1. What this repository is, in 2 sentences
  2. The constraints that must absolutely be observed: each item of §2.1–2.4 as a one-line imperative per item. Do not write reasons; attach the `PROMPT.md` section number
  3. The discipline for parallel work (§4.5): the range of files that may be edited, how to commit, and that builds and the oracle are used only through the designated gateways
  4. Reading per role: the supervisor reads the full text of `PROMPT.md` and `PROMPT_AMENDMENTS.md`. Spec/Probe authors read §7.1 and §7.5–7.6. Implementers read §2.3 and §7.6. Reviewers read §2.3 and §4.4. Everyone reads `RULEBOOK.md`
  5. Frequently used commands (`make check`, `make conform FILTER=…`, how to make requests to the oracle and the build) in 10 lines or fewer
  6. When in doubt, follow the decision table of §3, and do not ask the human
- **What not to write:** Milestone details, progress, design history, long explanations. These are in `PROMPT.md`, `PROGRESS.md`, and `DECISIONS.md`.
- **Updates:** Only the supervisor and the `rule-amend` workflow may change it. Workers do not edit it. The constraint items (item 2 above) must not be made looser than §2, and must not be trimmed either. `tools/claudemd-check` checks the line-count limit, that there is a line corresponding to every item of §2, and that there is no inclusion syntax, and is included in `make check`. Countermeasures for recurring failures are written first in `RULEBOOK.md`; only those that are common to all roles and critical are promoted to `CLAUDE.md`.
- **Do not create `AGENTS.md`.** The only agent used is Claude, and when there are two, there are cases where only one of them is read.
- **Reinforcement for subagents:** At the top of the prompt a workflow passes to each agent, put "First read `CLAUDE.md`, then read the designated sections". This is so that the constraints are conveyed even if there is an execution path in which it is not loaded automatically.

**Mechanical enforcement (`.claude/settings.json` and hooks):** `CLAUDE.md` is merely read as context and has no enforcing power. The prohibitions are also stopped by settings and hooks, within the same M0 task.
- A setting that restricts the usable models to the two of §4.4.1.
- Deny rules: `git stash`, `git reset --hard`, `git clean`, `git push`, git operations that rewrite history. Direct execution of `ssh`, `scp`, and `rsync` (other than by the oracle daemon). Direct execution of `swift build` (other than by the build daemon). Writes to `PROMPT.md`.
- Pre-tool-use hooks: detection and rejection of extraction-type commands targeting the SDK (§2.1 item 2). Rejection of writes of image files into `conformance/` and `docs/`. Rejection of reads, by implementers, of `conformance/holdout/` and the corresponding goldens (the role is passed via an environment variable).
- Attach to the hooks and deny rules themselves an integration test per prohibited operation (actually attempt it and confirm that it is rejected). Changes that weaken the settings are detected by `tools/lint-integrity`, which makes `make check` fail.

---

## 9. Milestones

For each milestone, once all completion conditions are satisfied or the plateau rule of §3 holds, write a completion record (date, an excerpt of `STATUS.json`, the breakdown of what is unmet) in `DECISIONS.md`, update `README.md` (§8.2), and move on to the next. At the start, decompose the scope into areas of the granularity of §7.6 and write them in `BACKLOG.md`. The order is basically descending by "number of references in `TARGET_APPS`" as output by `tools/api-usage`.

### 9.1 List

**M0 Bootstrap**
- Work: **First, create `CLAUDE.md`, `.claude/settings.json`, and the hooks, and commit them (§8.3).** Then repository initialization. `tools/claudemd-check`. `LICENSE` (Apache-2.0), `NOTICE`, `THIRD_PARTY_NOTICES.md`, `tools/license-check` (§2.2). The first version of `README.md`, and `tools/readme-status` and `tools/readme-check` (§8.2). `tools/preflight`, `tools/stop-check`, `tools/usage-log`, `tools/lint-integrity` (the static checks of §2.3 and of §7.5 item 5). `nashiUnimplemented()`. Pin the environment in accordance with §3. The first versions of `harness/` and the full set of workflows of §4. The first version of `RULEBOOK.md` (extract rules from §2 and §7.1). ADR-0001 (the execution approach is fixed by §6.1).
- Completion conditions: `make build` and `make check` succeed. The supervisor completes one full cycle. All of the prohibited operations of §8.3 are actually rejected by the settings and hooks.

**M1 Judges and oracle infrastructure**
- Work: `ProbeKit`, `gen-registry`, `OracleHost`, `oracle/run.sh`, the oracle daemon and cache, the comparator, the ratchet. 300 probes for value-type Foundation (`String`, `Data`, `Date`, `Calendar`, the various Formatters, `JSONEncoder`, `URL`, `IndexSet`, etc.). Clones of `TARGET_APPS` and `tools/api-usage` (tallying imports and member references with swift-syntax). Tally per app the occurrence counts of `@objc`, `#selector`, `#if os(iOS)`, and ObjC sources, and write them in `docs/api-usage.md` (used for prioritizing M2 and M4).
- Verification of the judges: (a) all probes match across 3 runs on the Mac, (b) 10 kinds of deliberately broken implementations are all detected as `FAIL`, (c) a deliberately broken probe is detected as a ratchet violation.
- Completion conditions: All of the verifications above hold. `area-loop` has been trial-run on 3 areas. The plateau rule does not apply.

**M2 Bringing up the toolchain and the ObjC runtime**
- Work: (1) Build swiftc and the standard library with ObjC interop enabled on Linux. (2) Port objc4 to ELF. (3) Run the following acceptance tests on Linux.
- No upper limit is set on the number of tasks. When stuck, switch the means of realization in accordance with §6.2. The approach does not change.
- Acceptance tests:
  1. An `@objc` method of a Swift class inheriting from the root class equivalent to `NSObject` can be called with `#selector` and `perform`
  2. A class written in ObjC can be called from Swift, and a Swift class can be called from ObjC
  3. Conversion in both directions between `String` and the `NSString` equivalent, and between `Array` and the `NSArray` equivalent, works
  4. It can be built for a target on which `#if os(iOS)` is true
  5. With the configuration above, a test piece of pure Swift code written for M3 (a minimal implementation of Combine) builds and its tests pass
  6. The patch series can be mechanically rebased from the previous Swift release onto the current release (confirmation of trackability)
- Completion conditions: Tests 1–5 all pass. Test 6 is acceptable if it either passes or the cause of failure and the tracking procedure are recorded in `known-gaps.md`. Record the adopted means of realization in ADR-0002. The plateau rule does not apply. Until tests 1–5 pass, of M3 and later, only work that does not depend on the ObjC runtime (M3 Combine) may proceed in parallel; do not proceed to M4 or later.

**M3 Combine**
- Scope: The protocols, Subjects, `AnyCancellable`, each Publisher, all operators, Schedulers, `@Published`, `ObservableObject`, Foundation integration.
- Completion conditions: 100% API coverage, zero unimplemented traps. 1,200 or more probes, with a 100% pass rate on both public and holdout. Zero diffs over 100,000 fuzzer cases. At the end, write a retrospective of the loop in an ADR, and revise `RULEBOOK.md` and the workflows.

**M4 The ObjC-layer Foundation**
- Scope: The Foundation core of §6.1. The root class and protocols, strings, collections, numbers, `NSCoding` and archivers, KVC/KVO, notifications, RunLoop and timers, errors, `NSPredicate` and `NSSortDescriptor`, bridging.
- Completion conditions: The top 95% of `api-usage` (cumulative by reference count) is implemented. 3,000 or more probes, with a pass rate of 99% or higher. Zero diffs over 100,000 fuzzer cases. The 300 value-type probes of M1 continue to all pass.

**M5 One vertical slice**
- Scope: Geometry types, `CGColor`, rectangle fills, minimal `CALayer`, minimal `UIView`, basic `UIColor`, PNG encoding, minimal `NashiHost` (`screenshot`, `tree`), minimal `nashi build` (SwiftPM only).
- Completion conditions: 300 or more probes of solid-color views with nesting, transforms, transparency, rounded corners, and clipping, with a 100% pass rate (structure and sample points). A minimal app can go through `nashi build` → `nashi run` → `nashi tree`, and the tree matches the simulator's recording.

**M6 CoreGraphics and ImageIO**
- Scope: All of CoreGraphics and ImageIO from §8 L3, `UIGraphicsImageRenderer`, `UIBezierPath`, `draw(_:)`, `UIImage`, `UIImageView`.
- Completion conditions: The top 95% of `api-usage` is implemented. 1,500 or more probes, with a pass rate of 99% or higher. Zero diffs over 100,000 fuzzer cases.

**M7 Text**
- Scope: §8 L3', `UIFont`, measurement and drawing of attributed strings, paragraph styles, `UILabel`, the string measurement APIs.
- Completion conditions: 800 or more probes with the test fonts, with a pass rate of 98% or higher. The CoreText fuzzer satisfies the criteria of §7.3 over 50,000 cases. `SystemFont/` is tallied separately, at 90% or higher.

**M8 All of QuartzCore**
- Scope: QuartzCore from §8 L3, the `UIView.animate` family, `UIViewPropertyAnimator`.
- Completion conditions: 1,000 or more probes, with a pass rate of 99% or higher. For animations, the presentation values match at virtual times of 0, 25, 50, 75, and 100%. Zero diffs over 50,000 fuzzer cases.

**M9 Auto Layout**
- Completion conditions: 1,200 or more probes, with a pass rate of 99% or higher. Zero diffs over 200,000 fuzzer cases of satisfiable and unique constraint sets. Ambiguous and contradictory cases are tallied separately, at 95% or higher.

**M10 UIKit proper**
- Scope: The remainder of §8 L4. The basic order is: events and gestures → view controllers and navigation → scrolling → controls → tables and collections → text input → appearance → accessibility. Together with this, the storyboard/xib and asset catalogs of L0, and the interaction injection of L7.
- Completion conditions: The top 95% of `api-usage` is implemented. 6,000 or more probes, with a pass rate of 98% or higher. Zero diffs over 100,000 cases of the UIKit layout fuzzer. 5 or more of the UIKit-centric target apps launch and have a matching tree for the first screen.

**M11 SwiftUI**
- Scope: §8 L5. The basic order is: the type system and static display → layout → state and updates → controls → containers → presentation → animations and gestures → UIKit integration → App/Scene.
- Comparison method: Mount it in a hosting controller and record (a) the structure from `r.snapshot`, (b) the global frame of each element collected with `GeometryReader` and `PreferenceKey`, and (c) for a sequence of operations, the frames and the number of `body` re-evaluations after each step.
- Completion conditions: The top 95% of `api-usage` is implemented. 6,000 or more probes, with a pass rate of 98% or higher. Zero diffs over 200,000 layout fuzzer cases. 5 or more of the SwiftUI-centric target apps launch and match on the first screen.

**M12 Data and system services**
- Scope: §8 L6.
- Completion conditions: The imports of all frameworks referenced by `TARGET_APPS` resolve, and all referenced symbols are declared. 800 or more probes each for `CoreData` and `SwiftData`, with a pass rate of 98% or higher.

**M13 Build tools and test runners**
- Scope: Interpretation of `.xcodeproj`, build settings, resources, resolution of package dependencies, `XCTest`, the `XCUITest`-compatible runner, all commands of §8.1 (the portions needed by earlier milestones are implemented ahead of time, and the remainder is filled in here), `nashi mcp`, the GTK viewer.
- Completion conditions: `nashi build` succeeds with no additional configuration for all target apps except those excluded in §9.2. Each app's unit tests can be run with `nashi test`, and the breakdown of successes and failures matches the result of running them on the Mac. Every command and every option of §8.1 has an integration test, and the content of `nashi help --json` matches §8.1. All tests pass in an environment without GTK, and in an environment with GTK it is confirmed by automated tests (on a virtual display) that `nashi view` can attach, display, and forward input.

**M14 Scenario matching for the target apps**
- Work: For each app, define `apps/<name>/scenario.json` (launch → 10–30 interaction steps, recording the tree after each step). On the Mac, run it as an XCUITest and record; on Linux, run it with `nashi` and compare. For a mismatch, identify the API area that is the cause, reduce it to a minimal probe, and send it back to `area-loop`. Do not make app-specific accommodations.
- Completion conditions: For 15 or more apps, the trees of all steps match structurally.

**M15 Finishing**
- Work: Finishing `README.md` (§8.2), finalizing `known-gaps.md`, `docs/agent-guide.md` (the procedure for developing and verifying apps with `nashi`), the final run of all fuzzers, a CI configuration in which `make check` runs to completion on Linux alone, and compiling in `NOTES_FOR_HUMAN.md` the items to confirm before publication (the license list of all dependencies and the content of `NOTICE`, the isolation status of the APSL and LGPL components, the status of compliance with §2.1, and points that need legal review).
- User test: Give a new agent that has no context of this repository whatsoever only `nashi help` and `docs/agent-guide.md`, and have it solve the following 5 tasks. (1) Starting from `nashi new`, build a SwiftUI app with a list and a detail screen. (2) Build a form screen in UIKit and implement input validation. (3) Reproduce the defect of a given bug-containing app with `nashi` and fix it. (4) Build an API-integrated screen using `nashi network stub`. (5) Add a small feature to one of the target apps and make `nashi test` pass. Each task is graded by a different agent using `nashi assert` and `nashi replay`. The places where it stumbled (misunderstood commands, hard-to-understand errors, excessive output) are fixed in light of the design principles of §8.1, and retested.
- README reader test: Have a new agent with no context of the repository read only `README.md` and answer "What is this?", "What can it not do?", and "What is the first command to type?". If it cannot answer all 3 questions correctly, rewrite.
- Completion conditions: `README.md` satisfies the structure and length of §8.2 and passes the reader test. In a clean container, following only the steps in `README.md`, one target app can be built, run, and have its tree obtained. 4 or more of the 5 tasks of the user test pass without human help. After completion, the supervisor stops.

### 9.2 TARGET_APPS (fixed)

SwiftUI-centric:
1. pointfreeco/syncups
2. nalexn/clean-architecture-swiftui
3. apple/sample-food-truck
4. rarfell/dimeApp
5. apple/sample-backyard-birds
6. weiran/Hackers
7. planetary-social/nos
8. Dimillian/IceCubesApp
9. damus-io/damus
10. mlemgroup/mlem

UIKit-centric:
11. calleluks/Tofu
12. raivo-otp/ios-application
13. Finb/Bark
14. nextcloud/ios
15. mastodon/mastodon-ios
16. TortugaPower/BookPlayer
17. Ranchero-Software/NetNewsWire
18. Automattic/pocket-casts-ios
19. kickstarter/ios-oss
20. mozilla-mobile/firefox-ios

Each app is pinned to the commit at the time it was cloned in M1. An app that cannot be obtained, or that turns out to be unable in principle to run on Linux because of a dependency on prebuilt binaries for iOS, is removed from the targets with the reason written in `known-gaps.md`, and the denominator is still counted as 20. Do not include the apps' source or screenshots in this repository.
