# PROMPT.md — Nashi Project Master Instructions

This file is the sole top-level instruction of the repository; if it conflicts with any other file, including `CLAUDE.md`, this file takes precedence. It holds only rules that are in force; history is in `DECISIONS.md`. Agents get their standing instructions from `CLAUDE.md` (§8.3) and from their agent definition (§4.4), both derived from this file.

**Ask the human nothing.** Every situation that requires a judgment call is decided by "§3 Autonomous Decision Rules". You leave records for the human to read, but no mechanism for waiting on a reply exists. The human may type new instructions into the console (the session `./dev` leaves in the foreground, §4.6) at any time; they are followed.

---

## 0. What the human provides

`./dev` (§4.6) is the only way to start the loop. It runs `make setup`, which checks the following and prints exactly what is missing. These files outside the repository are the allowed external state; everything else lives in the repository, in `.worktrees/` (gitignored) and under `~/.cache/`.

| Item | Content |
|---|---|
| `~/.nashi.env`: `ORACLE_HOST`, `ORACLE_REPO_DIR`, SSH key | SSH destination and working directory on a Mac that has the latest officially released Xcode and the latest iOS simulator runtime installed. The human has already accepted the Xcode license and completed first-launch setup |
| `~/r2.env`: `R2_BUCKET`, `R2_ENDPOINT`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` | A private Cloudflare R2 bucket dedicated to screenshots, and an API token whose permissions are restricted to that bucket alone. The credentials stay on the Linux side, never on the Mac. The bucket is configured with a lifecycle rule that deletes objects 30 days after creation |
| `~/.cache/nashi-toolchain`, ccache | The pinned toolchain (`toolchain/fetch`) and the compiler cache shared by all worktrees |
| Claude | A signed-in Claude subscription plan. When a usage limit is reached, work waits for the reset (§3) |
| Execution environment | Linux. Reachable: this repository, restricted SSH to the Mac, package registries, the documentation on developer.apple.com, Apple's official OSS repositories, the `TARGET_APPS` repositories, and `R2_ENDPOINT` |
| Repository | Private. The agent performs no publishing operations (§2.4) |

The iOS version, device, Swift version, and test fonts are pinned by the agent, not by the human (§3).

---

## 1. Mission

**Nashi** is a compatibility layer that makes it possible to build iOS app source code on Linux and run, operate, and test it headlessly. It reimplements Apple's frameworks (Foundation on top of the ObjC runtime, Combine, CoreGraphics, CoreText, QuartzCore, UIKit, SwiftUI, and others) based solely on official documentation and oracle observation.

The standard of correctness: **matching the behavior of the latest officially released iOS simulator, as observable numerically through public APIs.** If the documentation and the simulator disagree, the simulator is correct.

**Pixel-level matching is not a goal.** What is compared is return values, event sequences, view and layer structure, frames, property values such as colors, and the accessibility tree. For the appearance of system UI (bars, materials such as Liquid Glass), match only the publicly exposed structure, frames, and effect on the safe area; the rendering may be "a plausible look of our own". Plausible means present: an agent that writes an app and looks at its screenshots on Nashi must not be misled, so a part of system UI that a user of iOS sees (the shape, rim and soft shadow of a bar's button, a round corner, a bar under a dark style) is drawn in a simple form and not left out. What is not drawn yet is a gap, named as one. This changes no judge: pictures decide nothing (§7.3), and a probe that asks for a material's exact pixels may stay a named gap.

**The rounding of a JPEG decoder is not a goal either.** Decoders may round differently, and the difference cannot be seen. The target takes the pixels that the adopted library (§2.2 item 2) decodes at full size, and carries no inverse transform or color conversion of its own to come closer to the simulator's there. The one exception is a picture decoded at a reduced scale: the library's own scaling differs from the simulator's by more than rounding, so the reduction that `ImageIO` has stays, and no further work goes into it. Size, layout, orientation, color space, metadata and which files decode must still match, and so must the picture itself: §7.3 allows the difference of rounding, not a wrong color or a shifted pixel.

**The last bits of a color conversion are not a goal either.** The simulator's own arithmetic leaves an error in the last bits of a `Float` component that `CGColor.converted(to:intent:options:)` returns, and nobody can see it. The target computes the published transfer curves and matrices; no code and no work goes into reproducing that error. The numbers must still match within the general tolerance of §7.3.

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
3. **Licenses that may be adopted (allowlist):** Apache-2.0, MIT, BSD-2-Clause, BSD-3-Clause, ISC, zlib, libpng, IJG, FreeType License (FTL), Unicode/ICU, BSL-1.0, University of Illinois/NCSA, and public-domain equivalents (CC0, Unlicense, SQLite's). For dual-licensed components, choose the side that is on the allowlist and record it.
4. **Usable under conditions:**
   - MPL-2.0: use unmodified, and keep it separated at the file level.
   - LGPL: only via dynamic linking to shared libraries installed on the system, and usable **only for optional features** (the GTK 4 viewer, additional codecs, etc.). Do not make it a required dependency of the frameworks themselves or of `nashi` itself. Do not incorporate its source.
   - SIL Open Font License 1.1 (OFL): font files only, unmodified, with their license file. Nashi may require such fonts, use them at runtime and ship them, for example as its default system font.
   - APSL 2.0: limited to Apple's official OSS (objc4, etc.). Isolate it in a dedicated directory and an independent library, preserve the original license notices, and confine the changes you make to within that library. Do not mix it into the same files as Nashi's own Apache-2.0 code.
5. **Not usable:** GPL, AGPL, SSPL, non-commercial-only, and code with an unknown license. Codecs known to involve patent royalties (such as HEIC, which uses HEVC) are not bundled with the product and are recorded in `known-gaps.md`.
6. **Selection criteria:** fits the allowlist, is widely used, is currently maintained, builds on Linux x86_64 and arm64, and does not require the network at runtime. If there are multiple candidates, choose the one with fewer dependencies and deterministic output. Record the selection in an ADR.
7. **How to incorporate:** either find the system package with `pkg-config`, or place version-pinned source in `ThirdParty/<name>/` together with its original license file. In either case, record the name, version, license, origin, and purpose in `THIRD_PARTY_NOTICES.md`, and reflect any required attribution in `NOTICE`. `tools/license-check` cross-checks the dependency list against the allowlist and detects missing records and license violations in `make check`.
8. **Apple's official OSS and the toolchain:** the official Swift toolchain and its dependencies (glibc, ICU, libcurl, libxml2, zlib), and Apple's official OSS (swift-foundation, swift-corelibs-*, swift-collections, swift-crypto, swift-syntax, swift-system, swift-numerics, libclosure, the CoreFoundation sources, objc4) may be used.
9. For development aids under `tools/` and things used only for test comparison (things not included in the product), common OSS may be used regardless of license. Test fonts must be OFL-licensed.
10. **Icons come from openly licensed icon sets, never from a model.** No agent draws, traces, or generates an icon, whether as SVG, as path code, or in any other form: what a model learned may include proprietary icons. Where an app or a system control shows one of Apple's system icons, Nashi shows a similar-looking icon of a set adopted under items 3, 6, and 7, found through a mapping table from Apple's symbol names to the set's names. Of the set's outlines Nashi changes only size, color, and mirroring; weights and filled forms are the set's own. Do not use a set made to imitate Apple's icons, whatever its license. Plain shapes that are parts of a control (rectangles, circles, lines, such as a switch's knob or an insertion point) are not icons.

### 2.3 Integrity of the implementation
1. Do not write special-case branches solely to make tests pass. Under `Sources/`, there must be no conditional branches that depend on probe names, golden values, or test inputs.
2. For unimplemented APIs, place only the declaration and call `nashiUnimplemented()` (which crashes immediately with the API name). Stubs that silently do nothing and stubs that return arbitrary values are prohibited. The only exceptions are the services explicitly defined as fakes in L6 of §8.
3. Do not rewrite probes or goldens to fit the implementation. Only a re-run of the oracle can update a golden. A probe may be deleted or skipped only when the quarantine rules of §7.2 apply, with one exception: the probe author may delete, through `tools/conform --discard` alone, a probe for which the oracle's last answer is a crash or a timeout of the simulator, which never had a golden and was never in a passing list (ADR-0108). How Nashi's own code does on a probe is never a reason to delete it.
4. A change must not make a probe listed in `conformance/PASSING.txt` for the modules it affects fail in its pre-merge check; the full run on `main` catches the rest, and any regression it finds becomes the top backlog item.
5. Do not justify workarounds with long excuse comments. Code that needs a paragraph-length justification is rejected in review.

### 2.3a Standing interpretations of §2.1–§2.3

These narrow or explain the items above; they are not part of the pinned text of §2.1–§2.3 and change only on the human's instruction.

- **Non-public APIs known from official OSS (§2.1 items 1 and 4).** Nashi may implement, and its own components may call, an API that has no documentation page when everything known of it (name, signature, behavior) comes from the sources of §2.1 item 4, and something needs it (official OSS that Nashi builds or runs sends it, or a target app does). The file that implements it names the repository and file the knowledge came from. Probes still call public APIs only. Nothing learned from a binary, the SDK, or the simulator runtime is ever a source. Text copied or adapted from an official OSS repository keeps that repository's license and place (§2.2).
- **Patent-royalty codecs (§2.2 item 5).** Such a codec may be used only when all of these hold: it is a system-installed shared library found with `pkg-config` and linked dynamically, with nothing of it in `ThirdParty/` or in any artifact Nashi produces; it is optional (Nashi builds, runs, and passes `make check` without it, and the API traps with `nashiUnimplemented` naming the missing library); its copyright license passes §2.2 items 3–5; it is recorded in `THIRD_PARTY_NOTICES.md` as an optional external dependency whose patent licensing is the deployer's responsibility, and in an ADR. Probes that need it live under a path the comparator can skip when the library is absent.
- **Reading is allowed; copying is what counts (§2.1 item 4, §2.2 items 4 and 8).** Looking at a permitted source (the documentation, Apple's official OSS, oracle observation) is always allowed, whatever its license. The test for licensing is whether a piece of Nashi can reasonably be considered a copy of that source: when the scope is large and it is reasonable to think so, the text lives under `ThirdParty/` (or the directory its license requires) with its license and notices; facts, constant values, names and the shape of an interface are not copies.
- **The GCC runtime libraries (§2.2 item 5).** Dynamic linking to the system's `libstdc++` and `libgcc_s` (GPL-3.0 with the GCC Runtime Library Exception) is allowed, as the Swift runtime itself links them; they are toolchain dependencies (§2.2 item 8), recorded in `THIRD_PARTY_NOTICES.md`.
- **`nashiUnimplemented` takes the API name (§2.3 item 2).** The call is `nashiUnimplemented("UIView.layoutSubviews()")`. The caller's source location is the host's job (from the crash backtrace).
- **Who writes the judged files (§2.3 item 3).** No tool call writes under `conformance/goldens/` or edits `PASSING.txt`, the holdout passing list, `STATUS.json`, or `quarantine.txt`: only the oracle daemon and `tools/conform --record` do. Implementers never edit probes.

### 2.4 Operations that must not be performed
1. Publishing the repository, pushing to external destinations, creating issues or PRs, publishing packages, sending email or posts. The one exception: `harness/push-main` pushes `main` to `origin/main` (fast-forward, never forced; it refuses if a credential value appears in tracked files). `git push` typed by hand stays denied; a failed push is reported and never fails the work.
2. On `ORACLE_HOST`, changing anything other than the working directory and the simulator. Installing or updating software, or performing actions that accept terms and agreements.
3. `git stash`, `git reset --hard`, `git clean`, force push, rewriting `main`'s history, `git commit -a`, blanket `git add`, adding remotes. `git rebase` is allowed on item branches only. Commit by explicitly specifying only the files you yourself changed. Workers write and commit only inside their item worktree; every commit to `main` goes through `harness/commit-main` or `harness/land` (§4.3).
4. Reaching the Mac through anything other than the oracle daemon (`harness/oracle-request`). No tool call uses `ssh`, `scp`, or `rsync` directly.
5. Editing `PROMPT.md` or `CLAUDE.md` as anyone but the planner, or the console on the human's instruction; each writes an ADR for anything substantive. §2 changes only on the human's instruction; `tools/lint-integrity` pins a SHA-256 of the text of §2.1–§2.3, and the pinned hash changes only on that instruction.

---

## 3. Autonomous Decision Rules

When you feel like asking the human, decide by this table, write an ADR in `DECISIONS.md` (number, date, purpose, situation, decision, rationale, rejected alternatives; the purpose says in a sentence what the decision is for, so that a later reader who has only the ADR can tell its intent from its means; an ADR written before the purpose line got one afterwards, marked by its source: read from the ADR or its commits (naming them), the human's confirmation, or `(inferred)` when it is a guess), and proceed. Append anything worth letting the human know to `NOTES_FOR_HUMAN.md` (on the assumption that no reply will come).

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
| An item is stuck (§4.5: the same failure of its own work came back three times in a row, eight landings of one run failed, or a status no fresh worker can settle) | It is parked with a one-line reason. The planner changes the approach and queues it again; if it sticks again after a change of approach, record it in `docs/stuck/` and move it to the end of the backlog. If it has been sent to the end twice, write it in `known-gaps.md` as a known gap and change the design of dependent tasks to assume it. An item that ended stuck for a cause outside its own work is queued again unchanged behind the `fix` of that cause, and that is not counted here. No count or condition that ends a run stuck is added or lowered without the human's word |
| A milestone's completion conditions cannot be reached | Plateau rule: if the relevant metric has improved by less than 0.5 points over the most recent 200 items, write the breakdown of what is unmet in `known-gaps.md` and move on. This rule does not apply to M1 and M2 |
| An exact match is extremely costly | Secure the match of structure and frames, and send the rest to `known-gaps.md` |
| Text: Unicode properties, normalization, case mapping, segmentation, collation, text encodings and conversions | Exact match with the simulator is not pursued (ADR-0155). The general behavior comes from ICU and the Swift standard library; Nashi writes only the API's shape and the Apple-specific differences that are documented or that a target app depends on, each citing its source. A difference that ICU or the standard library does not produce is recorded in `known-gaps.md` and its probes stay failing; no table recorded whole from the oracle is put in `Sources/`, and no probe is added to chase such an edge case |
| This file contains an error or contradiction | Within the range that does not touch §2, interpret it more conservatively, edit `PROMPT.md`, and write an ADR. A reading that changes how a rule is understood is decided by the planner (Fable), which edits the file itself |
| A usage limit has been reached | Wait for the reset; `harness/agent-run` waits and tries the step again (§4.5). Do not substitute a different model for a role, use a different account to get around the limit, or switch authentication modes. A role's work waits for its own model |
| Cannot connect to the oracle | The item is parked and stays queued, without counting as an attempt (§4.5). Do the work that can proceed with existing goldens alone. If this continues for 24 hours, write it in `NOTES_FOR_HUMAN.md` and keep working |

---

## 4. The development process

### 4.1 First principle: maximize throughput

**Maximize throughput: the finished items that reach `main` per hour, those of the highest priority first, without weakening a judge.** This is the objective of the harness, and every choice of how much runs at once is measured by it (ADR-0382).

**The usual means is to keep the machine's cores and memory as close to 100% busy as possible, all the time.** Idle cores and idle memory are waste. So is work that has to be done again: where load makes checks run out of time, landings repeat or runs get killed, fewer items at once finish more, and what blocks the most others goes first, alone if need be. Such a reduction ends with its cause. The only limits are: do not get OOM-killed, and do not exceed the Claude usage limits. Every rule below serves this, and so must every decision this file does not settle: many items at once, concurrent `make check` runs, a fast `make check`, compiler caching, no global build or check lock, no queue (except that on full processors landings begin their checks in order, because more at once end no sooner; ADR-0382, decision (8)), no static CPU partition, no fixed small concurrency. A resource value is derived at run time from the machine (`nproc`, `/proc/meminfo`) or from measured peaks, never written as a number sized for one machine.

Choose the smallest, most boring thing that works. Do not add process machinery, state files, daemons, counters, outer loops, watchers, marker files, or terminal multiplexers; nothing may screen-scrape a terminal.

### 4.2 Judges

Only the judges decide pass or fail: `make check`, `make conform`, the fuzzers, and the nightly. An agent's self-report never does.

**`make check` (per item branch; target at most 10 minutes, lowered whenever the machine allows):**
- Build (`tools/build`), unit tests, the license, SPDX and lint checks, and `tools/hook-test`.
- The public and holdout probes of the modules the change affects, and no others: `git diff --name-only main...HEAD` maps `Sources/<Module>/…` to `<Module>` and a probe or golden path to its module. A change under `Sources/ObjCRuntime/`, `Sources/NashiRuntime/`, `toolchain/`, `conformance/ProbeKit/` or the comparator also runs a small checked-in smoke list of probes sampled across all modules.
- It fails when a probe of those modules listed in `conformance/PASSING.txt` or the holdout passing list no longer passes (§2.3 item 4), or when the item's area has public and holdout pass rates more than 10 points apart (§7.4).
- Its output names holdout failures by area only; everything that names a holdout probe goes to a file under a path implementers cannot read.
- Everything inside it that can run in parallel does (build steps, test runners, probe builds and runs, lint jobs). It uses no fixed path outside its worktree except the shared caches, so any number of runs may execute at once, one per item worktree.

**Nightly (the full run on `main`):** the flow `nightly`, started by the dispatcher when `main` has advanced and the last run finished more than about 24 hours ago. In a fresh worktree `nightly-<date>` it runs every public and holdout probe, re-runs each failing probe once before calling it a regression, regenerates `PASSING.txt`, `STATUS.json` and the holdout passing list with `tools/conform --record` (newly passing probes are added, regressed lines removed) and commits them through `harness/commit-main`. For regressions it adds one `fix` item at the top of `BACKLOG.md` naming the failing areas (holdout failures by area only) and the commit range since the tag `nightly-good`; no bisect, no revert. A clean run moves the tag `nightly-good`. The worktree is removed at the end.

Items never write `PASSING.txt`, `STATUS.json` or the holdout passing list; only the nightly does.

**Flaky tests.** A test or probe that passes and fails on the same tree is disabled as soon as it is found: a probe is quarantined or its line leaves the passing list (the nightly and `tools/conform` do this), a unit test is put on a quarantine list that `make check` reads, so that its failure does not fail the check. For both, the loop itself does this, with no model and no one watching (ADR-0162): the judges that already rerun a failure (the nightly, `tools/conform`, the failure-origin judge of a failed landing) detect a test or probe that passes and fails on the same tree, the loop quarantines it, and the loop queues a `fix` item to repair and re-enable it. A flaky test never blocks product work or a landing; its `fix` item is not put first, but it is always in `BACKLOG.md`, after the product items, until the test is repaired and re-enabled. The checks that enforce §2 (the hook tests, `tools/lint-integrity`, `tools/claudemd-check`) are never quarantined.

### 4.3 Items, branches and landing

`BACKLOG.md` holds the work, in priority order, one line per item:

`- [ ] <kind> <id> [after=<id>,...] -- <one-sentence goal>`

`kind` is `area`, `baseline`, `fix`, `fuzz` or `app`. `tools/next-work` prints the next runnable item ids as JSON (unticked, every `after=` ticked, not running); `tools/next-work --done <id>` and `--stuck <id> <reason>` edit and commit the line. Item branches never modify `BACKLOG.md`.

**One item = one branch = one fresh worktree.** Branch `item/<slug>`, worktree `.worktrees/<slug>`, where `<slug>` is the id with `/` replaced by `_`. The worktree is created when the item starts and removed when it ends (landed, abandoned or stuck); worktrees are never pooled, reused, or kept to stay warm.

| Command | What it does |
|---|---|
| `harness/item start <id>` | Creates the worktree; checks out `item/<slug>` if the branch exists (a parked item), otherwise creates it from `main`. Prints the path |
| `harness/item park <id>` | Removes the worktree and keeps the branch (stuck or waiting items) |
| `harness/item abandon <id>` | Removes the worktree and deletes the branch |
| `harness/land <id>` | Run from the root checkout. Rebases the branch onto `main`, runs `make check` in the item worktree, then under the `main` lock rebases onto the current `main` again and fast-forwards `main` **without re-running `make check`, even if `main` moved meanwhile** (ADR-0340: the new tip is built first when both sides changed what the build reads, and after a passed check a conflict in pure record files alone, or in test files and gaps files alone, settled without any other change, repeats only the lints, the build and the tests that bear on them); removes the worktree and branch; runs `harness/push-main`; prints one JSON line (status, item, commit, per-phase seconds) |
| `harness/commit-main <paths> -m <msg>` | The one lock for every write to `main` in the root checkout: `BACKLOG.md` updates, the planner's output, the nightly's record, `PROMPT.md` / `CLAUDE.md` edits, and the fast-forward of `harness/land` |

`harness/land` statuses other than success:
- `conflict` (a rebase had a textual conflict; never auto-resolved), `check-failed` (with the path of the output) and `dirty` in paths an implementer may edit: the item's implementer session gets it, then landing starts over. After a `check-failed` the flow judges the failed commands again on the unchanged branch and on `main`'s tip (of a failed run of the probes only the areas its failures name, where they name any, ADR-0284); what fails on `main` too, or passed the second time, is not the item's and is not given to the implementer (§4.5). A conflict or a `dirty` in paths an implementer may not edit or read (goldens, holdout, `quarantine.txt`, probes, `api-docs/`), and a `dirty` of a baseline item, make the item stuck at once.
- `judge-changed` (the branch touches `Makefile`, `tools/conform`, `tools/comparator/`, `tools/lint-integrity`, `.claude/` or `harness/land`, and the item is not a `fix` whose id is under `harness/`): stuck with the reason. `root-dirty`: the run ends and the item stays queued (§4.6).

There are no reverts. A regression found on `main` becomes the top backlog item.

Commit messages: subject `[M<n>][<module>] <summary>` of at most 72 characters, a blank line, what changed and why. `harness/git-hooks/commit-msg` (installed by `make setup`) rejects other messages.

### 4.4 Roles

Each role's model is written in exactly one place, the `model:` field of its definition under `.claude/agents/`; a role that does not run in Claude Code names its harness there too (`harness: codex`), and flows pass neither. Only the models of this table are used, the settings restrict Claude Code to them and Haiku 5.5, and no model is substituted for a role that waits on a limit. Agents are launched only as these `nashi-*` types, and a worker only by `harness/agent-run` (§4.5).

| Role | Model | Job |
|---|---|---|
| `nashi-planner` | Opus 5.6 | All task decomposition: milestones, fuzz and app results, human requests → `BACKLOG.md` lines, and an ADR for milestone-shaping decisions. Checks a milestone's completion conditions and writes its completion record. Writes only `BACKLOG.md`, `DECISIONS.md`, and `PROMPT.md` and `CLAUDE.md` outside §2 (with an ADR for anything substantive); ends a running item only by its line in `BACKLOG.md`, and stops the starting of items only by the pause line (§4.6) |
| `nashi-spec-author` | Sonnet 5.6 | Reads official documentation; writes the spec memo, `api-docs` entries and API declarations. Never reads implementation code |
| `nashi-reviewer` | Sonnet 5.6 | The one adversarial reviewer of an item. Reads only `git diff main...item/<slug> -- . ':!conformance/goldens'`, assumes it is wrong, lists defects and §2.3 violations. Never fixes |
| `nashi-probe-author` | Sonnet 5.6 | Writes public and holdout probes and compile probes from the memo; repairs probes the oracle rejected; answers findings in probes. Never reads implementation code |
| `nashi-implementer` | GPT-6.2-Sol (Codex) | Implements and applies review findings. Never reads the holdout. Never edits probes |
| `nashi-console` | Opus 5.6 | The human's console (§4.6); keeps the loop working in a `/loop` and fixes the harness when it breaks |

Each role's standing instructions are in its agent definition, so the system prompt is the same for every task of that role; agents are not told to read sections of this file as a first step. Task-specific content goes at the end of the first user message, which ends with the fixed line `ITEM: <id>`. Nothing volatile (dates, progress, counters) goes into `CLAUDE.md`, an agent definition, or the start of a task message.

**The design is held at three places (ADR-0351).** Before the planner writes a goal it reads the lines of §6, §8 and §9.1 that name the item's module or subject; the goal carries what they demand or names the section, and departs from a line only together with an ADR and the change of that line. For the reviewer a departure from these lines is a must-fix finding: one the diff makes goes to its owner, one the goal itself asks for goes to the planner. An ADR written inside an item that chooses a format, a dependency or an architecture names the lines it was held against, and the planner reads such ADRs in its daily review.

**A measurement ends when the decision is plain (ADR-0337).** A goal that asks to choose by measuring names the deciding bound and has one round of all candidates first, the combination of the likely winners among them. Only candidates near the bound are repeated, and measuring stops as soon as no further run can change the choice. What known numbers can settle is computed and not measured. Nobody waits for an idle machine, since it is kept busy on purpose (ADR-0382): a cost is processor time on a `full` build, old and new code run in turn at the same load, the smallest of several runs of each is taken, and the load is stated. A goal that bounds a cost names processor seconds and what they are compared with; where the machine's load moves them, the ratio of the two decides. Load made on purpose, for a trial or in a test, is confined with all that runs under it to an eighth of the processors, two at least, and a goal's "every processor" means those (ADR-0382, decision (7)).

The planner orders the backlog: product items (those that change `Sources/` or add probes) come before process items, and a process item is queued only when a judge is wrong, a rule of §2 is at stake, or a product item cannot run. It keeps `BACKLOG.md` and `docs/known-gaps.md` to what is live; pruned content is deleted, not archived.

### 4.5 Flows

The loop runs without a model. Three flows under `harness/flows/`: `area`, `fix` and `nightly`, each the script of one item, run to its end by `harness/run-flow` as a process of its own. The driver and the flows are Python; the harness uses no JavaScript. A flow decides and its driver does: every agent step is a session started or continued by `harness/agent-run` (the implementer and the probe author keep one session each for the whole run of an item, the reviewer starts fresh each time; ADR-0153), and every command is run by the driver itself, however long it takes. Flows touch neither files nor the shell, use neither the current time nor random numbers, and name no model.

`harness/agent-run <role>` starts the session in the harness the role's definition names, in the root checkout, with the task on its standard input, and prints the answer as one JSON line.
- `claude` (the default): `claude -p --agent nashi-<role>` in `auto` permission mode, under the settings and the hook of §8.3. The session may start no agent, flow or scheduled job of its own.
- `codex`: `codex exec` with the role's model, the task preceded by `CLAUDE.md` and the body of the definition. Every command and patch passes `.claude/hooks/codex.py`, which applies the rules of `.claude/hooks/pretool.py` for the role and fails closed. Codex's own sandbox stays on unless the human wrote `NASHI_CODEX_SANDBOX=off` into `~/.nashi.env`.
- A step that a usage limit or an overloaded service stopped waits and is tried again with the same model. A session that gives no answer, or one its schema refuses, is replaced once by a fresh session of the same role with the same task; if that one fails too, the run ends stuck.
- After every implementer step the driver compares the item branch with what it held before: an implementer that changed a probe, a golden, a list of the judges or, outside an item under `harness/`, a rule or a tool ends the run stuck, whatever its harness.

**`area`** (also `baseline` items, which skip step 5; §7.6):
1. Command: `harness/item start`, then `make build` (in parallel with steps 2 and 3).
2. Spec author.
3. Probe author.
4. Command: `harness/oracle-request` (goldens are written into the item worktree), then `harness/commit-goldens`.
5. Work: the item's implementer session.
6. Review: reviewer.
7. Land: commands only (the lints before landing, then `harness/land`).

**`fix`:** Start (command: `item start` + `make build`) → Work (implementer) → Review (reviewer) → Land (commands). Its probe and oracle steps (the area's 3 and 4) run only when a finding is in a probe. `fuzz` and `app` items run as `fix` items whose main step is a command (the fuzz run, or the app build and tally); their result goes to the planner, which writes the new work to `BACKLOG.md`.

**`nightly`:** one command (§4.2).

Shared rules:
- Each phase starts only the roles that are its own: Spec and probes the spec author and the probe author, Work the implementer, Review the reviewer; Start, Oracle and Land run commands and start no agent. A phase that finds work for another role does not do it: it goes back to the phase of that role, and the flow runs on from there in order (Work → Review → Land). A must-fix finding in the code goes back to Work, and a failed or stopped landing (lints, `check-failed`, `conflict`, `dirty`) goes back to Work with the judge's output; every repair is reviewed again before the next landing.
- A finding in a probe or a golden (from the reviewer, or a `check-failed` caused by a probe) goes back to the probe step, then the oracle, then Work.
- Stuck tells the planner that the item's approach does not work; it is not a safety stop and not a penalty. No number of attempts ends a run stuck. Every failure a judge names, and every answer of another role, goes to the worker of the role that may answer it: the implementer's and the probe author's sessions are continued with it, so they keep what was already settled; the reviewer is a fresh session each time and gets its previous findings and the implementer's answer to them (ADR-0153). An implementer that raises again a probe finding the probe author has answered, after being given that answer, ends the run stuck as a disagreement for the planner. A run ends stuck, parked and recorded with `tools/next-work --stuck` and a one-line reason, only when the same failure of the item's own work came back three times in a row, the worker before the third having been told that the repair before it changed nothing. For `make check` and the lints before landing, "same" means that every failing unit of the landing before fails again; for `dirty`, the same paths; for probes without a golden and for a refused oracle request, probe trees the repair left unchanged. A run also ends stuck at a status no fresh worker can settle (§4.3; an implementer that changed a protected path; a tool that gave no valid result).
- A failure that is not the item's own (it fails on `main` too, or the same tree passed when judged again) uses up nothing. After a landing stopped only by failures that passed when judged again on the same tree, the flow lands again by itself, until one of them comes back or four such landings have followed each other (ADR-0382). Then, and when a failure is `main`'s, the run ends `blocked`: the item is parked, stays queued and is held for an hour, and the planner gets the failures and queues their fix.
- So that a flow ends: eight failed landings of the item's own work in one run end it stuck, the reason saying that each failed differently. A fourth conflict in one run ends it and the item is run again (ADR-0105). As a breaker for a flow defect, not a measure of progress, a run also ends stuck at its 25th Review, its 50th return to Spec and probes, or its 200th agent session (settings with these defaults, read in the daily review); the reason names the limit and carries the last findings and answers for the planner (ADR-0237).
- Oracle: Mac unreachable (`waiting-for-oracle`) parks the item, which stays queued and counts for nothing. A request the oracle refused for a fault of the probe tree goes to a fresh probe author and is asked again; any other refusal (`oracle-refused`) makes it stuck with the reason.
- A flow returns one short JSON line, which `harness/run-flow` prints and writes to `harness/state/runs/<slug>/result.json`: status, item, branch, short reason. Nothing an agent is told or answers is written under `harness/state/`.

### 4.6 The dispatcher, the console and `./dev`

`./dev`, at the repository root, is run by the human in their own terminal and never by an agent. It runs `make setup`, starts the profiler (`tools/profiler`, a read-only page on `0.0.0.0:8765`, for the human to read from another machine on the network, over Claude Code's transcripts) as a child process, starts the dispatcher in the background unless one is running, and runs Claude Code in the foreground as `nashi-console` in `auto` permission mode with the `/loop` of the console, inside a memory-limited scope when the system offers one. The hook and deny rules (§8.3) remain the hard guards. The dispatcher outlives the console; `tools/dispatch stop` ends it.

**The dispatcher** (`tools/dispatch`) is a process without a model. It keeps nothing but what is in git, `BACKLOG.md` and `harness/state/`, and reads them anew on every tick (20 s), so it can be stopped and started at any time. It refuses to start while a role's harness cannot run on the machine (`harness/agent-run --preflight`).
- **On start:** for every leftover item worktree that no run answers for, `harness/item park` if its branch has commits, otherwise `abandon`; the item stays in the backlog.
- **Record:** a run that ended is recorded from its one JSON line: `landed` with `tools/next-work --done`; `stuck` with `harness/item park` and `tools/next-work --stuck`; `waiting-for-oracle` parks the item, which stays queued and is held for an hour; `blocked` does the same and puts the failures into the planner's inbox. A run that ended without a result, or whose landing found the root checkout dirty, is parked and stays queued, held for five minutes; three such runs of an item in a row make it stuck. What a result carries for the planner goes to the planner's inbox. Nothing is recorded while the planner runs.
- **Withdraw:** a run whose line the planner has marked stuck with a reason beginning `stuck: planner:`, or whose goal the planner has changed, or whose line the planner has removed, is stopped and parked at the next tick; the first stays held, the second starts again from its first phase, the third is not held, since no line is left to start it from. Moving a line, or its removal by another role, stops nothing.
- **Planner pause:** while `BACKLOG.md` holds the line `- pause: <reason> review=<ISO-8601 time>`, no item and no nightly is started; runs alive go on to their end, and recording, the watch and the planner go on. At the review time the planner is run to keep, move or delete the line. The planner never stops the dispatcher itself. The human's `tools/dispatch pause` is a separate hold; either one stops starting, and `tools/dispatch resume --planner` lifts the planner's until `BACKLOG.md` next changes.
- **Start:** one runnable item of `tools/next-work` per tick, as `harness/run-flow` in a session of its own. How many run at once is driven by utilization, not a fixed number: an item is started while `tools/load` shows CPU below about 90% and enough free memory for one more item's measured peak. An item of the first rank (ADR-0352) also starts on full processors, but only up to 12 items at work (a setting), among which a landing that only waits for another landing or for a place to check is not counted; beyond that an item of any rank starts only while the CPU was below the limit over the last 15 minutes, since more items on a full machine land fewer (ADR-0382). Among items of one rank, one that has only its landing left starts first. The only other caps are the usage limits and two settings: the items at work (default 16), among which an item that waits for the oracle's answer about an area is not counted, and all items (default 24) (ADR-0257). Nothing is started while it is paused or free disk space is below 10%.
- **Nightly:** started when `tools/nightly --due` says so and none runs.
- **Planner:** `nashi-planner` runs in one session that is continued each time it runs, so that it keeps what it decided and why; a new session starts only when the old one can no longer be continued (ADR-0147). It runs at once for a request of the human or of the dispatcher's watch, at once when nothing is runnable and a result or a stuck line waits for it, whether or not other runs are alive, and at once when no run is alive and `BACKLOG.md` changed since its last backlog pass. An alarm that names a waiting result is given together with that result. It also runs when nothing has been runnable for 30 minutes while `tools/load` shows room for another item, even with runs alive (ADR-0235); when such a run adds no line, the next one waits one hour, then two, doubling, and the wait starts again from 30 minutes once `BACKLOG.md` changes. Run for this cause, the planner refills the backlog from the current milestone's unmet completion conditions (§9.1), failing probes of landed areas and gaps kept in `docs/known-gaps.md` included. When the lines of the current milestone cannot fill the room, the planner starts the next milestone behind them and refills from it as well; no line of the next milestone stands before one of the current, and the current milestone is judged on its own conditions (ADR-0251). The results of runs (stuck, blocked and the like) are not handed over one by one: they are given together at most every three hours, or at once when nothing is runnable or running, so that the planner judges them side by side and asks whether they share a root and whether a rule is wrong before it adds a fix. Once a day it reviews the last day's ADRs, stuck items and harness fixes as a whole and removes, merges or rewrites rules and items outside §2 on its own decision. In that review it also deletes from `DECISIONS.md` the ADRs no longer needed: those nothing outside `DECISIONS.md` cites, those whose rule is now a tool with tests, and those recording a single incident or a settled rule; an ADR that sources, the harness, `PROMPT.md` or `CLAUDE.md` cite by number is deleted only after the citation is rewritten. The text stays in git's history and the number is never reused (`harness/adr-number` keeps its reservations).
- **Watch:** the dispatcher watches itself at every tick without a model and raises an alarm for a known pattern of breakage; each alarm goes to the planner's inbox and shows in `tools/dispatch status`, where the console's `/loop` reads it. Nothing is reverted automatically.
- It writes one line per event to `harness/state/dispatch/events.jsonl`.

**The console** is the session `./dev` leaves in the foreground, for the human to type into. `./dev` starts it with a `/loop` that keeps the loop working: it checks that the dispatcher, the planner and every run are alive and making progress, and fixes the harness when it breaks, covering what the planner cannot do (ADR-0239, ADR-0240). It leaves product code and the judges alone and asks the planner when the cause is there. Nothing in the loop waits for it: what the planner wants done it writes in `BACKLOG.md`, `DECISIONS.md`, `PROMPT.md` or `CLAUDE.md`, or queues as an item. While `./dev` is closed nobody does this watching.
- It reports from `tools/dispatch status` and `tools/dispatch events`, and reads whatever else it needs.
- A request for new work or a change of priority goes to the planner with `tools/dispatch plan "<request>"`.
- `tools/dispatch pause` and `resume` stop and restart the starting of items; `tools/dispatch cancel <id>` stops one run, parks its branch and holds the item until `tools/dispatch release <id>`.
- It adjusts at its own discretion how many items run at once, and which, to maximize throughput (§4.1, ADR-0382), with the commands above. It says so in its report when it holds items back, and lets them go on when the cause is gone.
- It edits `PROMPT.md` and `CLAUDE.md` on the human's instruction (§2.4 item 5).

### 4.7 No agent waits on a long command

A prompt cache must never expire while an agent waits.
- The flow's own steps are not an agent's: item start with the first build, `land` (with `make check`), `oracle-request`, the nightly, fuzz runs and app builds are commands of a flow, run by `harness/run-flow`, which has no context to keep.
- A worker keeps its session across a long command of its own work. It runs the command through `harness/long-run`: `start` runs it detached in the item worktree, each `wait` returns within 240 s, repeated until `state=exited`, and the worker goes on in the same session with the result. Because each call returns within the cap, the session's next request comes before its cache expires. Ending a session to have a command run and starting a fresh worker to read the result drops the whole cache and the context, and is never the means (ADR-0143). Implementers still prefer narrow, fast commands (`make build` of their module, `make conform FILTER=<Module>/<Area>`). There is no path by which a worker hands a command to the flow: if `harness/long-run` is refused or fails, that is a defect of the harness, reported in the worker's answer and fixed there (ADR-0145). A command a worker runs through `harness/long-run` is stopped after one hour (ADR-0121).
- For every agent the hook denies Bash with `run_in_background` and any `timeout` above 240000 ms; the settings cap the Bash timeout at 240 s. `harness/long-run` is how the console and every role that runs builds or tests run a longer command.
- The planner, the spec author and the reviewer run no builds, tests or oracle requests at all (hook-enforced).
- A worker starts and steers no item, flow or agent session: `tools/dispatch`, `harness/run-flow` and `harness/agent-run` are denied to it (hook-enforced).

### 4.8 Builds, caching and resources

- Builds run directly in each worktree through `tools/build` (`make build`): the package, the Nashi-target modules, ProbeKit with the probe host, and the staged probes. There is no build daemon and no build queue.
- Caching uses existing tools only: ccache for C and Objective-C (one cache under `~/.cache` shared by all worktrees), and the Swift compiler's own compilation caching where it works on the pinned toolchain. Never invent a build cache, copy `.build` between worktrees, or write a hash-keyed artifact store. One exception (ADR-0357): the one build of `main` that the last landing made, and one of `main` in the kind that Work steps use, may be kept and copied into a fresh worktree for its first build of that kind, without anything of a probe run; the nightly never reads either. The check of a landing takes the first of them only when everything the target's build reads is the same as what it was made from, as a whole, and never the second nor single units of either (ADR-0364).
- Every build and check uses all cores; the kernel shares the CPU among concurrent runs (cgroup `cpu.weight` if needed, never a CPU quota).
- Memory is the real limit. Each run gets a cgroup `MemoryMax` through `harness/limited`, sized from measured peaks, so one runaway test is killed alone; all runs together stay under a ceiling of about 90% of RAM.
- If free disk space falls below 10%, the dispatcher starts nothing until the build caches are cleaned (`ccache -C`; `.build` of parked or finished worktrees is gone with them).
- The oracle daemon is the single gateway to the Mac: it processes `oracle/queue/`, caches results keyed by the hash of the probe source and the environment, and never runs the same thing twice.

---

## 5. State files

| File | Content |
|---|---|
| `BACKLOG.md` | The work, in priority order, in the line format of §4.3, with a heading that names the completed milestones. The input to `tools/next-work`; lines that are not items are ignored |
| `CLAUDE.md` | Short instructions automatically loaded into every session (§8.3) |
| `DECISIONS.md` | ADRs (number, date, purpose, situation, decision, rationale, rejected alternatives) |
| `NOTES_FOR_HUMAN.md` | Reports for the human (no reply is awaited), kept to what is still live |
| `conformance/STATUS.json`, `PASSING.txt`, the holdout passing list | Generated by the nightly |
| `docs/known-gaps.md`, `docs/known-gaps/<Module>/<Area>.md`, `docs/stuck/` | Known gaps and their reasons: an area's own entries in the area's file, everything else and the sections written before ADR-0254 in the one file; records of stuck items |

All state is in git and these files; nothing relies on memory across sessions.

---

## 6. Architecture

### 6.1 Execution approach (fixed): Linux-native with an ObjC runtime
- Port objc4 (Apple's official OSS) to Linux (ELF, glibc).
- Rebuild swiftc and the standard library for a custom target with ObjC interop enabled. On this target, `#if os(iOS)` and `canImport(UIKit)` must evaluate to true. The fork is kept in `toolchain/` as a patch series so that tracking upstream can be done mechanically.
- On top of the ObjC runtime, implement `Foundation` (`NSObject`, `NSString`, collections, KVC/KVO, `NSCoding`, `NSNotificationCenter`, `NSRunLoop`, and others), and make the Swift-side bridging (`String`⇔`NSString`, etc.) work. CoreFoundation may be based on the official OSS sources. For value types (`Date`, `URL`, `Data`, etc.), reuse swift-foundation as much as possible.
- Both aarch64 and x86_64 build and run. Every judge runs natively for the architecture of its machine; nothing is judged under emulation or cross-compiled. The goldens are the arm64 simulator's, and no golden, probe, tolerance, timeout, quarantine line or list changes for the architecture: where Nashi's code computes a value, a probe that passes on one architecture and fails on the other is a defect in the code. On a host new to the project, the nightly runs on `main` before anything lands.
- Each framework has the same module name as Apple's and matches the shape of the public API (class names, selectors, inheritance relationships, protocols). The implementation language is basically Swift (with `@objc`).

### 6.2 Changes of means of realization permitted within this approach
The approach itself does not change, but the means of realization may be switched when stuck (write an ADR). Examples:
- If the objc4 port proves difficult: while using the objc4 sources partially, rewrite the parts that depend on Mach-O and dyld (image registration, section scanning) for ELF. If even that is difficult, implement yourself — referring to the definitions in the official OSS — a runtime that can interpret, as-is, the Apple-format ObjC metadata the compiler emits.
- If the toolchain patches grow too large: shift the changes away from the compiler proper toward the target definition, the standard library's build configuration, and linker scripts.

### 6.3 Which toolchain builds what
Everything under `Sources/` is built with Nashi's toolchain for `<arch>-nashi-linux-gnu`. Probes move to the target area by area: `conformance/TARGET_AREAS.txt` lists the areas whose probes are built for the target and judged against that build; every other area's probes are built and judged with the official toolchain. Only the item that implements an area under `Sources/` adds its line, and no line is ever removed. A listed area's probe that does not compile for the target is `FAIL`; nothing is skipped. An area that is not listed is a baseline area (§7.6). M4's completion needs every Foundation area listed.

### 6.4 Repository layout

```
PROMPT.md  CLAUDE.md  BACKLOG.md  DECISIONS.md  NOTES_FOR_HUMAN.md
LICENSE  NOTICE  THIRD_PARTY_NOTICES.md
ThirdParty/           External sources incorporated with pinned versions (with original license files)
Package.swift  Makefile  dev
.claude/settings.json Deny rules and hook configuration (§8.3)
.claude/hooks/        Pre-tool-use hook, and its adapter for Codex sessions
.claude/agents/       Role definitions (§4.4)
.worktrees/<slug>/    Item worktrees (gitignored, §4.3)
harness/              item, land, commit-main, push-main, long-run, limited, oracle-request, oracle-daemon, agent-run, run-flow
harness/flows/        area, fix, nightly (§4.5)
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
  goldens/<Module>/<Area>/<name>.json            Numbers and text only. Images are not kept in git (§7.8)
  goldens/_holdout/<Module>/<Area>/<name>.json   Goldens of holdout probes (§7.4)
  regressions/  fonts/  quarantine.txt  STATUS.json  PASSING.txt  TARGET_AREAS.txt
oracle/
  OracleHost/  run.sh  queue/  cache/  ORACLE_ENV.json
fuzz/<Module>/Generator.swift, Interpreter.swift   fuzz/minimize/
api-docs/<Module>.json    Public API list transcribed from the official documentation (§7.5)
tools/                    build, conform, next-work, load, dispatch, profiler, gen-registry, api-usage, lint-integrity, …
docs/spec/  docs/known-gaps.md  docs/known-gaps/<Module>/<Area>.md  docs/stuck/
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
4. Only probes for which all 3 runs matched exactly are made into goldens. Those that did not match are appended to `quarantine.txt`. A run that gives a public probe its golden removes a holdout golden of the same id; the opposite direction is refused.
5. For probes that crashed or timed out, do not create a golden; return the logs. The author fixes it as an error on the probe side, or discards it when §2.3 item 3 allows.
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
| `<private>` nodes | Their existence and the structure of their children are not compared. Public-class nodes beneath them are compared by their frame in the window coordinate system. In the tree of an app (`tools/app-scenario`) also the product of their `alpha`, 0 where hidden, down to the public node is compared, as `alpha` is (ADR-0283) |

Pixels decoded from a JPEG are compared with a tolerance for the decoder's rounding (§1, ADR-0303), whether a probe records them as bytes or as components. Its size is measured, no larger than the adopted library needs, and it applies to the fields that hold such pixels and to nothing else.

A component of a converted color that a probe records by its bits is compared as the number those bits stand for, by the general floating-point rule above (§1, ADR-0311). This applies to the fields that hold the bits of such components and to nothing else; NaN and infinity must match in kind and sign.

Results are `PASS` / `FAIL` / `NO_GOLDEN` / `QUARANTINED` / `TRAP`. A change that loosens a tolerance requires writing an ADR and is limited to the smallest directory unit.

Screenshots — neither the Mac-side ones nor the Linux-side ones — are not used for pass/fail determination. The judges look only at the numbers in the table above. For the Linux-side `nashi screenshot`, only sanity checks (it is not pure white; elements are drawn at the positions their frames say) are performed, in unit tests.

### 7.4 Holdout
- About 20% of the probes are placed in `conformance/holdout/`, their goldens in `conformance/goldens/_holdout/`. Implementers read neither.
- The holdout is run only by `make check` (inside `harness/land`, a command of the flow), by the flow for the area of an item before its review (ADR-0355), and by the nightly, never by an implementer. If the difference between the public and holdout pass rates of the item's area exceeds 10 points, it is deemed overfitting and the check fails. The difference is also taken without the public probes that do not pass and that the area's gaps file names (§7.6); the check fails only when both exceed 10 points, and which of them did is written only in the sealed output (ADR-0339). The only thing conveyed to the implementer is the names of the failed areas; everything that names or quotes a holdout probe is written only under a path the hook keeps implementers from reading.
- An overfit failure is repaired from the public side: the probe author, who may read both sets, adds public probes for the inputs and rules that the public set leaves out, also where the probe set is closed (§7.6), and the implementer makes the target follow what they show. The holdout probes stay as they are, and no public probe or goal says that it came from them (ADR-0355).

### 7.5 Understanding the public API (without using the SDK)
1. **Transcribe from the documentation:** Read the official documentation pages of the target module and, for each symbol, record the name, kind, declaration signature, availability, and whether it is deprecated in `api-docs/<Module>.json`. Do not record the descriptive text.
2. **Verify with compile probes:** For each symbol, generate a probe that merely references that API with its types (e.g. assigning a method to a variable of the expected function type). If the build passes on the Mac, the understanding of the signature is correct. If it does not pass, fix `api-docs` based on the diagnostic messages. If the same probe builds on Linux, Nashi's declaration matches.
3. **Supplement with builds of the target apps:** Of the unresolved symbols produced by `app` items, add to `api-docs` only those whose corresponding page could be confirmed in the documentation.
4. API coverage = (the number of symbols whose compile probe passes on Linux and that are not unimplemented traps) ÷ (the number of symbols in `api-docs` that are available in current iOS and not deprecated).
5. Nashi's modules must not have public symbols that are not in `api-docs` (checked by `tools/lint-integrity`). A public override in a subclass is such a symbol of its own: it gets an entry under the subclass's name and area, with the URL of the inherited member's page, and a compile probe recorded on the oracle (the unit tests of a module's public symbols check this; `tools/lint-integrity` alone accepts an override through its superclass). A public witness of a protocol requirement is likewise a symbol of its own (`VStack.body`, `Color.==(_:_:)`): where the documentation gives the member no page under the conforming type, its entry stands under that type's name with the URL of the requirement's page, is written only when the type's own page lists the conformance, and has a compile probe recorded on the oracle.

### 7.6 The standard loop for finishing one API area (the `area` flow, §4.5)
1. **Select:** An `area` item returned by `tools/next-work`. The granularity is "a unit that one agent finishes in a few hours" (e.g. `UIStackView`, `Combine/Subjects`).
2. **Spec memo:** Read all of the relevant documentation and write, in `docs/spec/<Module>/<API>.md`, a bulleted list of behaviors and the URLs. Enumerate points that are not described as "Unspecified: confirm with a probe".
3. **API declarations (spec author):** Update `api-docs`, write the public declarations, and make the bodies `nashiUnimplemented("<Type.member>")`.
4. **Probes (probe author):** The compile probes, and at least 3 per public symbol (normal, boundary, interaction with other APIs). At least 1 for each "unspecified" item. About 20% go to the holdout.
5. **Oracle:** Register in the queue. Fix or discard probes that produced build errors, crashes, or quarantine.
6. **Implement:** Until all public probes are `PASS`.
7. **Adversarial review:** one reviewer; must-fix findings go back to step 6 (or to step 4 when they are in a probe), and the repair is reviewed again.
8. **Land:** `harness/land` judges with `make check`, the holdout included; a failure goes back to step 6.

**Bound of the review.** The probes of an item are a closed set once its second review round begins, and from the start for a `fix` or `app` item, whose goal names or counts any probe it may add. After that no probe is asked for or added; every probe and golden the branch holds stays as it is, and each passes on the target or is named in the area's gaps file with what the oracle records and what the target gives. A goal that says no probe is added or changed closes the set; a probe the branch holds all the same, with its golden, stays (§2.3) and is no unmet point of that goal. A review finding that would need a new probe or an oracle request the flow cannot make is written into the gaps file as open, not verified against the oracle, and does not send the item back. Findings that still go back are a violation of §2.3, a crash or a hang, lost data, and a wrong result in ordinary use that a probe or golden on the branch, or the item's own command, shows. Words of a goal that every input, rule or combination be recorded or shown by a public probe ask for that within the number of probes the goal counts: while places are left the probe author adds the probe, also in a closed set, and what is then unrecorded is a gap and no unmet point of the goal, unless one of the four kinds of finding above is shown (ADR-0355). A goal may set a narrower bound; it never needs to repeat this one (ADR-0276).

**What an implementer could not do.** A point of the goal that the implementer reports as unmet, with its other work committed, goes to the reviewer. It stays open, named on the branch and handed to the planner at the landing, only when what the goal is for is reached, what is missing is a measurement, a rarer case or a rest that leaves main no worse, and neither §2, a judge or a limit, nor a result is touched by it. Any other point holds up the landing (ADR-0404).

**When no rule explains the recordings.** Once the probe set is closed, an input whose recorded values follow no rule the item can find does not keep it open. If the input is one of ordinary use, the target computes it by the best rule found from all the recordings; if it is a rare one, the call traps with its name. Either way the probe stays failing and is named in the area's gaps file with what the oracle records, what the target gives and which recording could settle it, and it is no unmet point of the goal. No value is fitted to a single input, and §2.3 holds here as everywhere (ADR-0309). The number of times a `body` is evaluated is such a value: it matches where a rule is found, and where one round of step-by-step recordings gives none, the counts are a named gap. That covers the counts alone. Every other record of the same probe (what is shown, stored, called back or presented) equals its golden, a test on the target holds it, the reviewer checks it, and a count whose difference changes one of these is a defect (ADR-0313).

**Single pixels in a line of an app.** In an item under a backlog heading "First app first", what is laid out, sized, stored, called back or read through accessibility matches the recordings, and so does the color of an area of one color. How single pixels come out where an image is filtered, an edge is antialiased, or colors run or blur into each other (gradients, shadows, blurs, materials) gets at most one round of recordings to find the rule. After it the target draws by the best general rule or the nearest filter Nashi has, and a probe that differs only there stays failing with its golden, is named in the area's gaps file with its largest difference, and is no unmet point of the goal. Judges, tolerances, probes and goldens stay as they are, a probe that passes on `main` still passes (§2.3), and no table of values measured by the oracle is put under `Sources/` for it. Other areas keep the rule above alone (ADR-0313). That a visible part is drawn at all is no question of single pixels: where such an item draws something, a unit test takes the picture of a session (`nashi screenshot`) and finds each part, texts among them, by its color inside its frame. A tree that lists a part does not show that it is painted.

Fuzzing is not a step of the loop: the planner queues `fuzz` items per module (§7.7).

**Baseline areas.** An area not listed in `conformance/TARGET_AREAS.txt` (§6.3) cannot be changed by anything under `Sources/`, so its item is of kind `baseline`: the unit is the spec memo, the `api-docs` entries, the probes and their goldens, with nothing under `Sources/`; no implementer runs and the reviewer reads the probes and the memo. Every non-quarantined probe must have a golden and a Linux result (`PASS`, `FAIL` or `TRAP`, never `NO_GOLDEN`). `FAIL` and `TRAP` results stay out of `PASSING.txt`, are listed in the area's file `docs/known-gaps/<Module>/<Area>.md` (never as a new section of `docs/known-gaps.md`, ADR-0254), and are owed by the later `area` item that implements and lists the area.

### 7.7 Differential fuzzers
- **Generator (Linux):** From a seed value, deterministically generates JSON representing a sequence of operations. 80% valid inputs, 20% boundary and invalid inputs (zero size, negative values, NaN, contradictory constraints, empty arrays, huge values).
- **Interpreter (a probe built on both sides):** Reads the JSON, executes the corresponding API calls, and records the results. Because the JSON is passed at runtime, no rebuild per case is needed.
- **Execution:** Put batches of 1000 cases into the oracle queue and compare by the rules of §7.3.
- **Minimization:** Diff cases are minimized by delta debugging of the operation sequence and saved in `conformance/regressions/`. From then on, `make conform` always runs them.
- Inputs that crash the simulator side are added to the generator's exclusion rules.
- **Coverage (ADR-0349):** `fuzz/<Fuzzer>/coverage.json` says what the fuzzer covers, and `tools/fuzz-coverage <Fuzzer>` judges it. The file names the modules it tests and holds: a row for each kind of input and each compared output that the table below names; every type of these modules with an implemented member (by `api-docs/`, the passing compile probes and the traps in `Sources/`, as `tools/api-coverage` reads them), as one the fuzzer is about or as one it is not, with the reason; and for each type it is about a row for each implemented function, method, initializer, operator and property. A type that an input or output of the table is made of is one the fuzzer is about. A row, which may name several members of one type, names the operation of the generator that exercises them, or the reason they are left out: the simulator has no repeatable answer, the input ends its process, a gaps file names it as open, or a queued item adds it. The judge counts from cases the generator makes in that run, never from what a README says: how often each operation comes, and the share of cases with a boundary or invalid input, which it tells by the operands. The coverage is complete when no row and no type is missing, every operation named occurs and its code names the members, that share is at least 20%, and no row waits for a queued item. A new member without a row fails no landing; the judge lists it.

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
- **Retention period:** 30 days. Deleted automatically by the bucket's lifecycle rule. `tools/r2 put` checks the rule before uploading: a rule that can be read and does not expire objects within 30 days refuses the upload; when the token may not read the lifecycle configuration (HTTP 403), the upload is allowed by the human's instruction while `NASHI_R2_UPLOAD_ALLOWED` is set. If an expired image becomes necessary, re-capture it.
- **Relationship with git:** Do not commit image bodies to git (`.gitignore` and `tools/lint-integrity` exclude images such as `*.png` from `conformance/` and `docs/`. Self-made input images for tests may be placed only in `conformance/fixtures/`; `README.md` has no images). R2 keys may be written in spec memos, ADRs, and `docs/stuck/`.
- **How to use them:** They may be looked at freely wherever useful — root-cause investigation, review, checking the placement of our own rendering of system UI, checking scenario screens, and so on. Even when what was read from an image is reflected in the implementation, pass/fail is decided by the numbers of §7.3.
- **Keeping them private:** Do not make the bucket public. Do not hand signed URLs to anyone outside. Do not put images of the simulator or of the apps in `README.md` or other documents intended for publication.

---

## 8. Components to implement

- **L0 Toolchain and build:** The swiftc fork and build scripts. `nashi build` (reads SwiftPM packages and `.xcodeproj`, and produces an executable linked against Nashi and a bundle). Info.plist. Asset catalogs (colors, image sets). `.strings` / `.xcstrings`. storyboard/xib (interpret the XML directly. The format is inferred from documentation and samples; compatibility with Apple's compiled format is not needed).
- **L1 Runtime:** The objc4 port, Blocks, autorelease pools, weak references, the Swift–ObjC bridge, `NashiRuntime` (unimplemented traps, the virtual clock, main RunLoop integration).
- **L2 Foundations:** The ObjC-layer Foundation (§6.1), `NSAttributedString`, `UserDefaults`, `Bundle`, the sandbox directory layout, `Timer`, `URLSession` (with response injection), `Combine`, `Observation` integration, `os.Logger`.
- **L3 Graphics:** `CoreGraphics` (geometry types, transforms, paths, bitmap drawing, fill/stroke/clip/gradients/shadows/blending, color spaces, images), `ImageIO` (using existing FOSS codecs: decoding of PNG, JPEG, GIF, and WebP, and encoding of PNG and JPEG), `QuartzCore` (`CALayer` and the major subclasses, implicit and explicit animations, transactions, timing functions, `CADisplayLink`, compositing). All time is the virtual clock.
- **L3' Text:** Font parsing, glyph rasterization, and shaping are left to existing FOSS; on top of that, implement the APIs and behavior of `CoreText` (fonts, lines, framesetters, line breaking, truncation). Values observed through public APIs, such as line-break positions and truncation results, are matched to the oracle. The product brings openly licensed fonts in place of the system font (ADR-0270, ADR-0295, ADR-0307), and the judge compares what depends on them loosely (§7.1).
- **L4 UIKit:** App and scene lifecycle. The responder chain, hit testing, touch delivery, gesture recognizers. `UIView` and the drawing and layout cycles. Auto Layout (constraint solver, anchors, layout guides, safe area, `UIStackView`). View controller containment, modals, and transitions; navigation; tabs. `UIScrollView` (inertia, bounce). `UITableView`, `UICollectionView` (flow, compositional, diffable data source). Labels, text input, the keyboard. The full set of controls. `UIImage`, `UIColor` (dynamic colors), `UIFont`, Dynamic Type, traits, `UIAppearance`. Alerts. Accessibility. The rendering of system UI may be a simple look of our own, but its visible parts are drawn and not left out (§1), and the public structure, frames, and contributions to the safe area and layout margins must match.
- **L5 SwiftUI:** `View`, `ViewBuilder`, modifiers. State management and differential updates via a dependency graph. Layout (size proposals, Stacks, `Grid`, `Layout`, `GeometryReader`, alignment guides). `Text`, `Image`, `Shape`, `Canvas`, `Color`. Animations, transactions, gestures. `List`, `ScrollView`, `NavigationStack`, `TabView`, `sheet`, `alert`, `Form`, controls. UIKit integration. `App` / `Scene`. Container types are built on top of L4. For material and glass-effect modifiers, match the shape of the API and the effect on layout, and draw a plausible look (a translucent fill, a rim, a soft shadow) instead of nothing (§1); its pixels are not matched.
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
nashi build --plan [--leave-out-missing] [<path>]
                                     Print how the project description is read, without building
nashi install <app-id> <executable>  Register a prebuilt executable under an app ID, for `nashi run <app-id>` (ADR-0215)
nashi clean [<path>]                 Delete build products
```

#### Sessions
```
nashi run [<path>] [--name <session>] [--device <preset>] [--appearance light|dark]
          [--locale <id>] [--timezone <id>] [--text-size <category>]
          [--arg <a>]... [--env <K=V>]... [--url <url>] [--window]
          [--network stub|live] [--audio off|device] [--fixtures <dir>] [--wait]
                                     Build (if needed), launch, and print the session ID. With --window, also open a GTK window
                                     Defaults: stub answers requests by injected responses only, off opens no sound device (ADR-0313)
                                     --fixtures answers every request from a directory; --wait returns when the app exits
nashi sessions                       List running sessions
nashi stop [<session>] [--all]       Terminate a session
nashi relaunch [--keep-data]         Relaunch the app with the same settings
```

#### Observation
```
nashi ui [--depth <n>] [--max-nodes <n>] [--all]
                                     Return an overview of the accessibility elements as an indented listing with references (@e1…)
nashi tree [--layers] [--no-client|--bring-client]
                                     The entire view hierarchy (same schema as the oracle's snapshot). The last two read it
                                     without, or bring, the accessibility client (docs/spec/NashiHost/SessionRequests.md)
nashi inspect <selector>             All properties of one element
nashi screenshot [-o <file.png>] [--element <selector>] [--scale 1|2|3]
                                     Write a PNG and print its path
nashi snapshot [-o <dir>]            Capture ui, screenshot, and the recent logs together
nashi logs [--tail <n>] [--since <cursor>] [--level debug|info|error]
                                     The app's logs. Also returns a cursor for next time
nashi diff <snapshotA> <snapshotB>   Structural diff of two snapshots
nashi audio                          The app's audio players and audio session by their public state, without a sound device (ADR-0376)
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
nashi swipe <x1>,<y1> <x2>,<y2> [--duration <seconds>] [--hold <seconds>]
                                     --hold rests the finger before it lifts, so that no content runs on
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
nashi notification tap <identifier>  Tap a delivered notification (ADR-0324)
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
  7. Current status: milestone progress and a small table of per-module conformance rates. Generated automatically from `conformance/STATUS.json` and the completed-milestones heading of `BACKLOG.md` by `tools/readme-status`
  8. An overview of how it works in 5 lines or fewer (that it is a reimplementation based on official documentation and oracle observation), and links into `docs/`
  9. License (Apache-2.0. Bundled third-party code is in `THIRD_PARTY_NOTICES.md`), and one sentence stating that the project is unaffiliated with Apple
- **Accuracy:** Every command written in it must be one that has actually been run and confirmed in a clean container (`tools/readme-check` extracts the code blocks and runs them in a fresh export of `HEAD` in a temporary directory, and is included in `make check`). Do not write unimplemented features as though they work. Do not hide known limitations; link to `docs/known-gaps.md`.
- **What not to write:** Internal development procedures (explanations of this file or of the flows), exaggerated promotional language, rows of badges, images of any kind.
- **When to update:** In M0, place a first version with only the summary, status, and license. On completion of each milestone, update the status table and the descriptions of the commands that work as of that point. Finish the whole thing in M15.

### 8.3 `CLAUDE.md` and mechanical enforcement

`CLAUDE.md` is the file that Claude Code automatically loads at the start of every session, so it is part of every agent's prefix: keep it short, stable, and limited to what must be obeyed. Do not rename this `PROMPT.md` into it or incorporate it wholesale.

- **Structure (in this order):**
  1. What this repository is, in 2 sentences
  2. The constraints that must absolutely be observed: each item of §2.1–2.4 as a one-line imperative per item, without reasons, with the `PROMPT.md` section number
  3. Rules common to all roles, and how to start an item, land, build, check and queue the oracle
  4. When in doubt, follow the decision table of §3, write an ADR, and do not ask the human
- **What not to write:** dates, progress, counters, milestone details, design history, long explanations.
- **Updates:** only the planner, or the console on the human's instruction, changes it. The constraint items must not be made looser than §2, and must not be trimmed. `tools/claudemd-check`, part of `make check`, makes three checks: at most 100 lines, no `@` includes, one line per §2 item.
- **Do not create `AGENTS.md`.**
- Role-specific rules live in the role's agent definition (§4.4), not here.

**Mechanical enforcement (`.claude/settings.json` and `.claude/hooks/pretool.py`):** `CLAUDE.md` is merely read as context and has no enforcing power. The prohibitions are also stopped by settings and the pre-tool-use hook. A worker's role is its agent type (`nashi-implementer` is role `implementer`), whether it is a session of its own started by `harness/agent-run` or a subagent; an unknown agent type has no privileges; a session without an agent type, or started as `nashi-console`, is the console. A Codex session passes the same rules through `.claude/hooks/codex.py`, its role given by `harness/agent-run`.
- Settings: the models usable in Claude Code are restricted to those of §4.4 and Haiku 5.5, and the Bash timeout is capped at 240 s.
- Denied for everyone: extraction-type commands targeting the SDK and Apple places (§2.1 item 2); reading third-party reimplementation sources (§2.2 item 1); image files written into `conformance/` or `docs/`; hand edits of goldens, the passing lists, `STATUS.json` or `quarantine.txt`; publishers and external sends; `git push` (only `harness/push-main`), `git reset --hard`, `git clean`, `git stash`, filter-branch and filter-repo, reflog deletion; `ssh`, `scp`, `rsync` (only the oracle daemon, an ordinary process started by `harness/oracle-request`; no tool call is exempt).
- Denied by role: implementers reading `conformance/holdout/`, `conformance/goldens/_holdout/` or `oracle/queue/`, and editing probes; workers editing `.claude/`, `tools/`, `Makefile` or `harness/`, and writing or committing outside their item worktree; every subagent running Bash in the background or with a timeout above 240000 ms; the Fable roles running builds, tests or oracle requests.
- The hook and the deny rules have an integration test per prohibited operation (`tools/hook-test`: actually attempt it and confirm that it is rejected). Changes that weaken the settings are detected by `tools/lint-integrity`, which also pins the SHA-256 of §2.1–§2.3 of this file; both are part of `make check`.

---

## 9. Milestones

For each milestone, once all completion conditions are satisfied or the plateau rule of §3 holds, the planner writes a completion record (date, an excerpt of `STATUS.json`, the breakdown of what is unmet) in `DECISIONS.md` and updates the completed-milestones heading of `BACKLOG.md`; `README.md` is updated (§8.2), and work moves on to the next. At the start, the planner decomposes the scope into items of the granularity of §7.6 and writes them in `BACKLOG.md`, with an ADR that explains the decomposition. Where a milestone's conditions ask for fuzzer cases, they count only if the generator that made them had complete coverage (§7.7) at that time, and the completion record quotes the judge's output. The fuzzer and its coverage file are among the first items of a milestone that asks for cases, written while its areas are, with rows that wait for the items still queued. The planner reads that judge's record when the milestone starts and again when an area of the module lands, and queues what is missing then, before the long run and not after it (ADR-0349). A later milestone's items may run beside the current one's where they do not depend on it. The order is basically descending by "number of references in `TARGET_APPS`" as output by `tools/api-usage`.

**First app first.** From M6 on, the first goal is that `nalexn/clean-architecture-swiftui` (§9.2) works: built unmodified by `nashi build`, it launches, and the trees of its scenario (M14: list, search, detail, flag sheet, back, with the network stubbed) match the simulator's at every step. The items this app needs, of any milestone from M6 to M14, come before the items it does not need; an area is taken only as far as the app uses it, and what is left of the area is a later item. The completion conditions of the milestones stay as they are. While this app's items cannot fill the machine, M6's items run beside them, whether the app needs them or not; items of later milestones that the app does not need wait until its first screen matches (ADR-0278). The order of work is all that changes: §2, the probes and the judges hold as for every item, and nothing is made for this app alone.

**Then the human's app.** The first app's scenario matches since 2026-12-23, so the first goal is that `peryaudo/fizzlemo-ios` (§9.2, app 21) fully works, networking and audio included, by the same order of work: its items, of any milestone, come before those it does not need (ADR-0312). M6's items run beside them where there is room. Fully means: built unmodified by `nashi build`; the trees of a scenario through its screens match the simulator's at every step; its requests reach a real server over the network when the run allows it; and its music and sounds are decoded and can be heard on a machine with a sound device. Tests stay headless and repeatable: they use injected responses, need no network and no sound device, and check the audio by the player's public state.

### 9.1 List

**M0 Bootstrap**
- Work: `CLAUDE.md`, `.claude/settings.json`, and the hook (§8.3). Repository initialization. `tools/claudemd-check`. `LICENSE` (Apache-2.0), `NOTICE`, `THIRD_PARTY_NOTICES.md`, `tools/license-check` (§2.2). The first version of `README.md`, and `tools/readme-status` and `tools/readme-check` (§8.2). `tools/lint-integrity` (the static checks of §2.3 and of §7.5 item 5). `nashiUnimplemented()`. Pin the environment in accordance with §3. `harness/`, the agent definitions and the flows of §4. ADR-0001 (the execution approach is fixed by §6.1).
- Completion conditions: `make build` and `make check` succeed. One item lands through the loop of §4. All of the prohibited operations of §8.3 are actually rejected by the settings and the hook.

**M1 Judges and oracle infrastructure**
- Work: `ProbeKit`, `gen-registry`, `OracleHost`, `oracle/run.sh`, the oracle daemon and cache, the comparator, the ratchet. 300 probes for value-type Foundation (`String`, `Data`, `Date`, `Calendar`, the various Formatters, `JSONEncoder`, `URL`, `IndexSet`, etc.). Clones of `TARGET_APPS` and `tools/api-usage` (tallying imports and member references with swift-syntax). Tally per app the occurrence counts of `@objc`, `#selector`, `#if os(iOS)`, and ObjC sources, and write them in `docs/api-usage.md` (used for prioritizing M2 and M4).
- Verification of the judges: (a) all probes match across 3 runs on the Mac, (b) 10 kinds of deliberately broken implementations are all detected as `FAIL`, (c) a deliberately broken probe is detected as a ratchet violation.
- Completion conditions: All of the verifications above hold. The `area` flow has landed 3 areas. The plateau rule does not apply.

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
- Completion conditions: 100% API coverage, zero unimplemented traps. 1,200 or more probes, with a 100% pass rate on both public and holdout. Zero diffs over 100,000 fuzzer cases. At the end, write a retrospective of the loop in an ADR, and revise the agent definitions and the flows. The Foundation integration stays required, under the ordinary judges, in the milestone that brings the Foundation types it rests on (`Timer`, `NotificationCenter`, `URLSession`, `RunLoop` and the like; it may be cut into one area per type); M3's completion does not wait for it, and its completion record names it as unmet scope.

**M4 The ObjC-layer Foundation**
- Scope: The Foundation core of §6.1. The root class and protocols, strings, collections, numbers, `NSCoding` and archivers, KVC/KVO, notifications, RunLoop and timers, errors, `NSPredicate` and `NSSortDescriptor`, bridging.
- Completion conditions: The top 95% of `api-usage` (cumulative by reference count) is implemented. 3,000 or more probes, with a pass rate of 99% or higher. Zero diffs over 100,000 fuzzer cases. The 300 value-type probes of M1 continue to all pass.

**M5 One vertical slice**
- Scope: Geometry types, `CGColor`, rectangle fills, minimal `CALayer`, minimal `UIView`, basic `UIColor`, PNG encoding, minimal `NashiHost` (`screenshot`, `tree`), minimal `nashi build` (SwiftPM only).
- Completion conditions: 300 or more probes of solid-color views with nesting, transforms, transparency, rounded corners, and clipping, with a 100% pass rate (structure and sample points). A minimal app can go through `nashi build` → `nashi run` → `nashi tree`, and the tree matches the simulator's recording.

**M6 CoreGraphics and ImageIO**
- Scope: All of CoreGraphics and ImageIO from §8 L3, `UIGraphicsImageRenderer`, `UIBezierPath`, `draw(_:)`, `UIImage`, `UIImageView`.
- Completion conditions: The top 95% of `api-usage` is implemented. 1,500 or more probes, with a pass rate of 99% or higher. Zero diffs over 100,000 fuzzer cases that hold both halves of §7.7, geometry and paths as well as drawing commands, and its boundary and invalid inputs (ADR-0348). The tight box of a set operation on paths with a curve in an operand is tallied separately, at 98% or higher; what lies inside the answer is not (ADR-0335).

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
- Work: For each app, define `apps/<name>/scenario.json` (launch → 10–30 interaction steps, recording the tree after each step). On the Mac, run it as an XCUITest and record; on Linux, run it with `nashi` and compare. For a mismatch, identify the API area that is the cause, reduce it to a minimal probe, and queue it as an `area` or `fix` item. Do not make app-specific accommodations.
- Completion conditions: For 15 or more apps, the trees of all steps match structurally.

**M15 Finishing**
- Work: Finishing `README.md` (§8.2), finalizing `known-gaps.md`, `docs/agent-guide.md` (the procedure for developing and verifying apps with `nashi`), the final run of all fuzzers, a CI configuration in which `make check` runs to completion on Linux alone, and compiling in `NOTES_FOR_HUMAN.md` the items to confirm before publication (the license list of all dependencies and the content of `NOTICE`, the isolation status of the APSL and LGPL components, the status of compliance with §2.1, and points that need legal review).
- User test: Give a new agent that has no context of this repository whatsoever only `nashi help` and `docs/agent-guide.md`, and have it solve the following 5 tasks. (1) Starting from `nashi new`, build a SwiftUI app with a list and a detail screen. (2) Build a form screen in UIKit and implement input validation. (3) Reproduce the defect of a given bug-containing app with `nashi` and fix it. (4) Build an API-integrated screen using `nashi network stub`. (5) Add a small feature to one of the target apps and make `nashi test` pass. Each task is graded by a different agent using `nashi assert` and `nashi replay`. The places where it stumbled (misunderstood commands, hard-to-understand errors, excessive output) are fixed in light of the design principles of §8.1, and retested.
- README reader test: Have a new agent with no context of the repository read only `README.md` and answer "What is this?", "What can it not do?", and "What is the first command to type?". If it cannot answer all 3 questions correctly, rewrite.
- Completion conditions: `README.md` satisfies the structure and length of §8.2 and passes the reader test. In a clean container, following only the steps in `README.md`, one target app can be built, run, and have its tree obtained. 4 or more of the 5 tasks of the user test pass without human help. After completion, the planner pauses the loop (§4.6).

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

The human's own app, added on 2026-12-23 (ADR-0312):
21. peryaudo/fizzlemo-ios

Each app is pinned to the commit at the time it was cloned in M1. An app that cannot be obtained, or that turns out to be unable in principle to run on Linux because of a dependency on prebuilt binaries for iOS, is removed from the targets with the reason written in `known-gaps.md`, and the denominator is still counted as 20: app 21 is not counted in the 15 of 20 (§1), it has to work besides them. Its repository is private, so nothing of its source, texts or assets enters a document, a commit message or a test either. Fixtures and examples are invented from the documentation of the public format or API and never cut down from the app's files, from the first commit on: a commit keeps what a later one removes, and a branch is not rewritten (§2.4). Do not include the apps' source or screenshots in this repository.
