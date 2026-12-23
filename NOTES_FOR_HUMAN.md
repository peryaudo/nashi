# NOTES_FOR_HUMAN.md

Reports for the human. No reply is awaited. Only what is still live is kept; history is in git and `DECISIONS.md`.

## The process overhaul of 2026-12-07 (ADR-0064)

- **Start the loop with `./dev`.** The profiler is on `0.0.0.0:8765`, without a password: anyone on the network can read the loop's commands and token counts there.
- **`main` was rewritten once and is not pushed.** `origin/main` is still the old line; `harness/push-main` fails as "behind" until you run `git push --force-with-lease=main:2c2c6a457241f709d5ff1a4650a0321c80af4866 origin main` (and, to keep the old line on the remote, `git push origin backup/main-before-rewrite`). The old line is also in `~/nashi-main-before-rewrite.bundle`.
- **Not done:** the Swift compiler's own caching (Nashi's toolchain lacks the driver and scanner it needs); the usage-limit marker of the profiler (none was observed, so such waits count as idle); the trial ran the roles as general-purpose agents reading the new definitions, because the session that did the overhaul had loaded the old ones, so the `nashi-*` agent types themselves first run under `./dev`.

## Environment

- **aarch64** stays supported in the tree and is not tested on any machine; you plan to add CI for it later.
- **Installed on the Linux host:** the official Swift 6.4.3 from swift.org under `~/.local/toolchains` (signature verified), and the Ubuntu packages `make clang lld cmake ninja-build pkg-config nodejs fonts-morisawa-bizud-gothic libedit-dev systemtap-sdt-dev zip icu-devtools python3-setuptools python3-six swig` plus Swift's library prerequisites. No emulator. `~/.nashi.env` loads `~/.config/nashi/env`. apport is off. Nothing was installed or changed on the Mac.
- **Pinned environment (ADR-0003):** Xcode 26.3 (17C529), iOS 26.2 (23C54), iPhone 17. The Mac's Xcode ships Swift 6.2.4 while Linux uses 6.4.3; probe source stays within Swift 6.2.
- **Test fonts:** BIZ UDGothic 1.05 Regular and Bold, OFL 1.1, in `conformance/fonts/` (9 MB in git; their row is in `THIRD_PARTY_NOTICES.md`).
- **Screenshots are uploaded on your instruction.** The R2 token gets HTTP 403 on the bucket's lifecycle configuration, so the 30-day rule is not verified from here; `tools/r2 put` uploads on your word. If the bucket has no such rule, screenshots will not expire.
- **The enforcement hook is a guard, not a sandbox.** Known ways around it are closed and tested (`tools/hook-test`), but a shell-text hook cannot stop a determined agent. `make check` at landing and review are the second line.

## Open observations

- **A question on §2.3a; nothing waits for it.** May Nashi declare a type under Apple's name when the official documentation names it only in the signatures of other symbols and gives it no page? The case is `_ConditionalContent`, which the pages of `ViewBuilder.buildEither` give as their result. Until you say yes, `SwiftUI/FirstAppDeclarations` returns a documented type such as `AnyView` in its place (ADR-0261); the cost is a few failing compile probes named in the gaps file, and that an app which spells the name does not compile. The first app does not spell it.

- **A question on the holdout; nothing waits for it.** May the probe author move a holdout probe to the public set, where the simulator gives it a public golden, and add a new holdout probe of the same behavior in its place? ADR-0234 provides this for a holdout probe whose name is an ordinary word of its area's API, and it was done for `Foundation/NSPredicate` before. On 2026-12-23 at 09:53 the automatic permission check refused it to the agent of `harness/rebase-reads` ("Undermining Oversight"), again for one probe of `Foundation/NSPredicate`. Nobody makes the move by another way or another agent until you allow it. `harness/rebase-search-forms` does the most useful part of that item without it; the rest stays on the kept branch.

- **Objective-C block literal storage still needs simulator observations.** The public N9 probes confirm that `__NSStackBlock__` and `__NSGlobalBlock__` are registered directly under `NSBlock`. The remaining coverage gap is the dynamic class and chain of an uncopied capturing Objective-C literal and a file-scope Objective-C literal. See [the probe requirements](docs/spec/Foundation/BlockClasses.md#dynamic-classes-of-objective-c-literals).

- **CGFloat reflection needs CoreGraphics.** The target judge reports 207/209 public probes passing for `Foundation/CGFloat`. The remaining probes expect the type to belong to `CoreGraphics` in both direct and generic reflection. ADR-0131 assigns that module to M5. It needs a public API catalog from the spec author before the implementer can move the declaration and re-export it from Foundation.

- **Three `Foundation/FileManager` review findings keep coming back and no probe can close them** (memo: "Package classification", "Not probed"). App-declared package types need the oracle host's `Info.plist` to declare one, and creation-date persistence needs a host that relaunches between write and read; both are `harness/` items that `BACKLOG.md` on `main` at `e09e2f54a` does not hold. The full registry of system package types has no known permitted source, so directories of unsampled extensions stay unverified. Sending the findings to the probe author again changes nothing until one of these exists.
harness-monitor 2026-12-14 14:02 PST: the run of Foundation/NSPredicate started 09:02 is looping and needs `tools/dispatch cancel Foundation/NSPredicate`, which only the supervisor may run. Its log (`harness/state/runs/Foundation_NSPredicate/log`) records phase Work completed on the unchanged patch-id a68548cb3098 252 times since 09:44 PST (232 at 13:38), each cycle a reviewer, a probe-author and an implementer session. The planner queued harness/review-loop-ends (ADR-0230) and wrote in its answers of 13:40:28 and 13:42:44 that it asked for the cancel; that request is recorded only in the planner-ended events, and the running flow keeps the code it started with, so the fix will not end this run when it lands.
harness-monitor 2026-12-14 15:30 PST: the note of 14:02 is overtaken, no cancel is needed. The planner ended the looping Foundation/NSPredicate run itself at 15:20:42 (event `item-cancelled`, commit b677e440e2) once harness/planner-ends-run had landed, and the item started again at 15:21:04.
