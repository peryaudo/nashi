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

- **Foundation/NSURLImplementation (ADR-0128).** The flow's `make test` run failed only in
  `URLComponentsTests.testURLObjectInitializerIsUnimplemented`. The `url-init` program
  called `NSURL()`, printed `returned` and exited normally. The test expects main's
  placeholder to trap. The branch had changed neither this test nor its program, and the
  item allows test repairs for stale counts in tests the branch changed. A replacement
  needs to keep the same `url-init` entry point and check normal exit, empty stderr and
  the exact results in `docs/spec/Foundation/NSURL.md` C8 and B9. Restoring the trap would
  break those public probes.
- **Block class names are placeholders.** No documentation page gives them; they are to be observed on the simulator (`Foundation/BlockClasses`).
