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

- **Objective-C block literal storage still needs simulator observations.** The public N9 probes confirm that `__NSStackBlock__` and `__NSGlobalBlock__` are registered directly under `NSBlock`. The remaining coverage gap is the dynamic class and chain of an uncopied capturing Objective-C literal and a file-scope Objective-C literal. See [the probe requirements](docs/spec/Foundation/BlockClasses.md#dynamic-classes-of-objective-c-literals).

- **CGFloat reflection needs CoreGraphics.** The target judge reports 207/209 public probes passing for `Foundation/CGFloat`. The remaining probes expect the type to belong to `CoreGraphics` in both direct and generic reflection. ADR-0131 assigns that module to M5. It needs a public API catalog from the spec author before the implementer can move the declaration and re-export it from Foundation.

## Landing hold for harness/long-run-codex

**Stuck under ADR-0146. The dispatcher must park this branch and mark the backlog item stuck. Do not land it.**

With `NASHI_CODEX_SANDBOX=off`, separate managed tool calls printed `start=ok` followed by `state=exited` and `exit=killed`. With the sandbox on, `codex sandbox` exited 1 before invoking long-run and printed `app-server socket directory must be a user-owned directory with mode 0700`. The hook refused a later sandbox retry.

The trials covered `setsid`, Python subreaping and descendant cleanup, a PTY, an inherited worker lock, and a systemd user scope whose user manager was unavailable. Unrestricted execution was rejected by automatic approval review. Explicit workspace-write and network settings, a private `XDG_RUNTIME_DIR`, and disabling daemon autostart reproduced the socket error. Legacy Landlock reported that filesystem-restricted execution requires bubblewrap for socket isolation. Acceptance still requires a successful start and a later wait in separate managed calls under both sandbox settings, within the current writable scope.
