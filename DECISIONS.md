# DECISIONS — architecture decision records

Format: number, date, situation, decision, rationale, rejected alternatives.
ADR-0002 is reserved for the means of realization adopted in M2 (PROMPT.md §9.1).

## ADR-0001 — Execution approach: Linux-native with an ObjC runtime

- Date: 2026-11-23
- Situation: The execution approach has to be settled before anything is built on it.
- Decision: The approach is the one fixed by PROMPT.md §6.1: port objc4 to Linux (ELF, glibc), rebuild swiftc and the standard library for a custom target with ObjC interop on which `#if os(iOS)` and `canImport(UIKit)` are true, and implement the frameworks on top with Apple's module names and API shapes.
- Rationale: PROMPT.md §3 fixes it. Target apps use `@objc`, selectors, KVO, and ObjC sources, which need a real ObjC runtime.
- Rejected alternatives: pure Swift without an ObjC runtime; a Mach-O loader. Neither is considered or prototyped (§3). When stuck, only the means of realization changes (§6.2).

## ADR-0003 — Pinned oracle environment and Swift toolchain

- Date: 2026-11-23
- Situation: §3 asks for the latest officially released iOS runtime installed on the Mac, its standard-size iPhone, and the latest official Swift release.
- Decision: Xcode 26.3 (17C529) on macOS 15.7.4; runtime iOS 26.2 (23C54); device iPhone 17; simulator device name `Nashi-Oracle-iPhone-17`; probes run with locale `en_US_POSIX` and time zone UTC unless they set their own. Linux toolchain: Swift 6.4.3 from swift.org (Ubuntu 24.04 aarch64), installed under `~/.local/toolchains`. All of it is recorded in `oracle/ORACLE_ENV.json` and `toolchain/SWIFT_VERSION`.
- Rationale: iOS 26.2 is the highest installed runtime and its build number has no seed suffix, so it is an official release; the Mac has 18.2–26.2 installed. iPhone 17 is the base model of the current line. Swift 6.4.3 is the newest entry in swift.org's release list.
- Consequence to watch: Xcode 26.3 ships Swift 6.2.4, older than the Linux toolchain. Probes are built by both, so probe and ProbeKit source must stay within the language accepted by Swift 6.2.
- Rejected alternatives: iPhone 17 Pro or Air (not the standard size); pinning Linux to 6.2.x to match Xcode (§3 says the latest official release).

## ADR-0004 — Test fonts: BIZ UDGothic Regular and Bold

- Date: 2026-11-23
- Situation: §3 asks for one OFL family with Latin and Japanese, Regular and Bold.
- Decision: BIZ UDGothic 1.05 (SIL OFL 1.1), `conformance/fonts/BIZUDGothic-Regular.ttf` and `-Bold.ttf`, taken from the Ubuntu package `fonts-morisawa-bizud-gothic`, with the license in `conformance/fonts/OFL.txt`.
- Rationale: OFL 1.1, plain TrueType files with static Regular and Bold weights (no variable-font axis to interpret), covers Latin and Japanese, 4.6 MB per file, obtainable from a package registry.
- Rejected alternatives: Noto Sans CJK (font collections of about 20 MB per weight); IPA fonts (IPA license, not OFL); variable fonts (weight selection would itself need verifying).

## ADR-0005 — Mechanical enforcement design

- Date: 2026-11-23
- Situation: §8.3 requires the prohibitions to be stopped by settings and hooks, per role.
- Decision:
  - `.claude/settings.json` restricts `availableModels` to `claude-fable-5-2` and `claude-opus-5-5` and carries deny rules for the prohibited git, remote-shell, and build commands and for edits of `PROMPT.md`.
  - One pre-tool-use hook, `.claude/hooks/pretool.py`, covers Bash, Write, Edit, Read, Grep, Glob. It parses compound commands, `sh -c`, and command substitution, and fails closed on malformed input. It is stricter than the deny list: it also rejects `git commit -a`, blanket `git add`, forced checkout, adding remotes, private worktrees, and Xcode tools outside the oracle daemon.
  - The role comes from `NASHI_ROLE` or from the subagent type (`.claude/agents/nashi-*.md`), which also fixes each role's model. Workflows launch every agent with an explicit model and agent type.
  - Daemons are ordinary processes started by `harness/*-request`; they are not tool calls, which is how "other than by the daemon" is realized.
  - Holdout goldens live in `conformance/goldens/_holdout/` so that a path rule can keep implementers away from them.
  - `tools/hook-test` feeds the hook the event of each prohibited operation; `tools/lint-integrity` fails `make check` if a deny rule, the model restriction, or the hook registration is weakened.
- Rationale: deny rules match only simple command prefixes; the hook closes the gaps (`git -C`, absolute paths, nested shells).
- Rejected alternatives: deny rules alone; one hook per prohibition (harder to test together).

## ADR-0006 — Harness design and starting concurrency

- Date: 2026-11-23
- Situation: §4 needs a supervisor loop, serialized gateways, and a starting concurrency for a machine with 6 cores and 15 GiB.
- Decision:
  - Start with 1 shard and 3 agents (`harness/concurrency.json`); `harness/adjust-concurrency` applies the 30% / 5% rule of §4.2, capped at the core count.
  - Build daemon: one per worktree, batches requests, one build per batch, runs under `harness/limited` (a systemd user scope with memory, CPU, and task limits).
  - Merge queue: `harness/merge-request` merges the shard into a detached worktree, runs `make check` there, and fast-forwards main only on success, so a rejection needs no reset.
  - Oracle daemon: single instance, processes `oracle/queue/`, keeps jobs queued while the Mac is unreachable.
  - Supervisor: `harness/supervisor` starts each cycle as an interactive session in its own tmux window and waits for the marker written by `harness/cycle-done`.
  - A seventh workflow, `task-loop`, handles infrastructure tasks that are not API areas (implement, review, fix, `make check`, merge).
- Rationale: half the cores is the §4.5 ceiling at the start; a detached merge worktree avoids every prohibited git operation.
- Rejected alternatives: merging in the root worktree and resetting on failure (needs `git reset --hard`); per-agent worktrees (§4.5 forbids them).

## ADR-0007 — Bootstrap session used a lower-tier model once for a documentation lookup

- Date: 2026-11-23
- Situation: Before `.claude/settings.json` existed, the bootstrap session asked the built-in `claude-code-guide` agent how Claude Code settings and hooks are written. That built-in agent ran on `claude-haiku-5-5`, which §4.4.1 does not permit for any role.
- Decision: Do not rely on its answer. Each fact used was confirmed independently: the hook was observed rejecting a live command, and the deny rules and model restriction are confirmed by the live attempts recorded in the M0 completion record. From now on every agent is launched with an explicit model, and `availableModels` blocks other models. The bootstrap session is not a supervisor cycle and is not in `harness/usage.jsonl`; cycles are counted from 1.
- Rationale: §4.4.1 says not to adopt the output of a replacement model; verifying against observed behavior meets that without redoing work.
- Rejected alternatives: ignoring the incident; rewriting the settings from scratch without the lookup (the same facts would be needed).
