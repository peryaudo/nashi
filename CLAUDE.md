# CLAUDE.md — Nashi

Nashi is a compatibility layer that builds iOS app source on Linux and runs, operates, and tests it headlessly.
It reimplements Apple's frameworks from official documentation and oracle observation only; correctness means matching the iOS simulator's public-API behavior numerically.

## Constraints (absolute; the section number in PROMPT.md is authoritative)

- [§2.1.1] Never disassemble or decompile Apple binaries or look at private symbols or headers; implement a non-public API only when all that is known of it comes from the §2.1.4 sources (Apple's official OSS among them), and never call one from a probe (§2.3a).
- [§2.1.2] Never extract API information from the SDK: even on the Mac, never open, search, or copy its headers, `.swiftinterface`, or `.tbd` files, and never run `swift symbolgraph-extract`, `swift-api-digester`, `nm`, `otool`, `strings`, or the like on the SDK or simulator runtime.
- [§2.1.3] The only thing done to Apple software: build your own test app with Xcode's tools, run it in the simulator, record public-API values, screenshots, and compiler diagnostics.
- [§2.1.4] Take specification facts only from developer.apple.com / WWDC materials, Apple's official OSS repositories, and oracle observation.
- [§2.1.5] Never transcribe documentation text; write own-words summaries plus URLs in `docs/spec/`; fetch at most one page per second, only needed pages, no mirroring.
- [§2.1.6] Store screenshots only in the R2 bucket; never put image bodies in git.
- [§2.1.7] Use only official releases of Xcode and runtimes, never betas.
- [§2.1.8] Never put Apple assets (fonts, icons, images, audio) in the repository or copy them from the Mac.
- [§2.1.9] Never move the SDK, simulator runtime, or any part of Xcode to Linux.
- [§2.2.0] License Nashi's own code Apache-2.0; start every Nashi source file with `SPDX-License-Identifier: Apache-2.0`.
- [§2.2.1] Never read, reference, or copy third-party reimplementations of Apple frameworks (GNUstep, OpenSwiftUI, Tokamak, Darling, WinObjC, ...).
- [§2.2.2] Use existing FOSS for generic non-Apple-specific components; write yourself only the layer that matches Apple's API shape and behavior.
- [§2.2.3] Adopt only allowlisted licenses: Apache-2.0, MIT, BSD-2/3-Clause, ISC, zlib, libpng, IJG, FTL, Unicode/ICU, BSL-1.0, NCSA, public-domain equivalents.
- [§2.2.4] MPL-2.0 only unmodified and file-separated; LGPL only by dynamic linking to system-installed shared libraries, only for optional features, never a required dependency, never its source; OFL 1.1 only for unmodified font files with their license file, which the product may require and ship; APSL 2.0 only Apple's official OSS, isolated in its own directory and library with original notices kept, your changes confined to it, never mixed into Apache-2.0 files.
- [§2.2.5] Never use GPL, AGPL, SSPL, non-commercial, or unknown-license code; never put patent-royalty codecs (HEVC/HEIC, ...) in the repository or the product; they may be used only as optional, system-installed external libraries whose license passes §2.2.3–2.2.4 (§2.3a).
- [§2.2.6] Select dependencies that are allowlisted, widely used, maintained, build on Linux x86_64 and arm64, need no network at runtime; record the choice in an ADR.
- [§2.2.7] Incorporate dependencies via `pkg-config` or version-pinned `ThirdParty/<name>/` with the license file; record each in `THIRD_PARTY_NOTICES.md` and `NOTICE`.
- [§2.2.8] Apple's official OSS and the official Swift toolchain with its dependencies may be used.
- [§2.2.9] Tools under `tools/` and test-only comparison aids may use common OSS of any license; test fonts must be OFL.
- [§2.2.10] Never draw, trace, or generate an icon yourself (SVG, path code, or any other form); show Apple's system icons by similar ones of an adopted openly licensed icon set through a mapping table by symbol name, changing only size, color, and mirroring; never use a set made to imitate Apple's icons; plain shapes of a control are not icons.
- [§2.3.1] Never write special-case branches to pass tests; nothing under `Sources/` may depend on probe names, golden values, or test inputs.
- [§2.3.2] Unimplemented APIs get a declaration whose body is `nashiUnimplemented("<Type.member>")`; never write silent or arbitrary-value stubs (only the §8 L6 fakes are exempt).
- [§2.3.3] Never rewrite probes or goldens to fit the implementation; only an oracle re-run updates a golden; delete or skip probes only under the §7.2 quarantine rules, or by `tools/conform --discard` one that crashed or timed out on the oracle and never had a golden or a passing line.
- [§2.3.4] A change must not make a probe listed in `conformance/PASSING.txt` for the modules it affects fail in `make check`; the nightly on `main` catches the rest, and a regression it finds becomes the top backlog item.
- [§2.3.5] Never justify a workaround with a long excuse comment.
- [§2.4.1] Never publish the repository, push anywhere, create issues or PRs, publish packages, or send email or posts; only `harness/push-main` pushes `main` to `origin/main`, fast-forward.
- [§2.4.2] On `ORACLE_HOST`, change nothing but the working directory and the simulator; never install, update, or accept agreements.
- [§2.4.3] Never run `git stash`, `git reset --hard`, `git clean`, a force push, or a rewrite of `main`'s history; `git rebase` only on item branches; commit only files you changed, by explicit path, inside your item worktree; `main` is written only by `harness/commit-main` and `harness/land`.
- [§2.4.4] Reach the Mac only through the oracle daemon (`harness/oracle-request`); never `ssh`, `scp`, or `rsync`.
- [§2.4.5] Only the planner, or the console on the human's instruction, edits `PROMPT.md` and `CLAUDE.md`, with an ADR for anything substantive; §2 changes only on the human's instruction.

## How work is done

- One item = one branch `item/<slug>` = one fresh worktree `.worktrees/<slug>` (`<slug>` is the item id with `/` replaced by `_`). Work and commit only inside it; it is removed when the item ends.
- Commit by explicit path: subject `[M<n>][<module>] <summary>` of at most 72 characters, blank line, what changed and why. Never `git add -A`, `git add .`, or `git commit -a`.
- Every tool call returns within four minutes. Run a longer command of your work with `harness/long-run start` and repeated `harness/long-run wait`, and go on in the same session; never end a session to have a command run. Item start, landing and oracle requests are steps of the flow (`harness/run-flow`).
- Nobody edits goldens, `PASSING.txt`, `STATUS.json` or `quarantine.txt` by hand; implementers never edit probes and never read the holdout.
- Workers never edit `CLAUDE.md`, `PROMPT.md`, `.claude/`, `harness/`, `tools/`, `Makefile` or `Package.swift`, except in an item whose id is under `harness/`.
- Agents are launched only as the `nashi-*` types, each with the model and harness its definition names; workers only by `harness/agent-run`, items only by the dispatcher (`tools/dispatch`).

## Rules for every role

- Take every fact about Apple behavior from the official documentation, Apple's official OSS, or an oracle observation, and cite which.
- When documentation and simulator disagree, the simulator is right, even if it looks like a bug.
- Report what a judge printed, not what you expect; a self-report never decides pass or fail.
- Screenshots never enter git; they go only to the R2 bucket through the oracle daemon.
- Nothing of a private app (`peryaudo/fizzlemo-ios`, PROMPT.md §9.2) enters git: invent fixtures and examples from the public format's or API's documentation, never cut them down from the app's files, since a commit keeps what a later one removes.
- When code disagrees with what `PROMPT.md`, `CLAUDE.md`, or a spec memo requires, change the code, never the requirement.
- A flaky test or probe is disabled as soon as it is found and never blocks product work; a `fix` item to repair and re-enable it is always queued.
- Never delete, invert, or loosen a test or check an earlier commit added; a replacement drives the same entry point and asserts at least as much. Checks that enforce PROMPT.md §2 (hook tests, `tools/lint-integrity`, `tools/claudemd-check`, tolerances, probes, goldens, quarantine) never change this way.
- Run through `harness/limited` any script or test that handles huge exponents, sizes, or counts; keep every test input's cost bounded.
- Everything that names or quotes a holdout probe (name, path, source, values, diagnostics, pass counts) is written only under paths the hook keeps from implementers (`conformance/holdout/`, `conformance/goldens/_holdout/`); stdout, stderr and other files carry only the failed areas' names and that file's path.

## Commands

```
harness/item start <id>                  # make the item's worktree (prints its path); park | abandon end it
make build                               # build this worktree (tools/build); `make test` also runs the unit tests
make conform FILTER=<Module>/<Area>      # run the area's public probes against the goldens
make check                               # the pre-merge judge: build, tests, lints, probes of the affected modules
harness/land <id>                        # the flow only, from the root: rebase, make check, fast-forward main
harness/oracle-request --area <Module>/<Area>   # the flow only: queue the area's probes for the oracle daemon
harness/commit-main <paths> -m <msg>     # the one way to commit on main in the root checkout
tools/next-work                          # the next runnable items of BACKLOG.md (JSON)
tools/dispatch status                    # console only: what the dispatcher runs; pause | resume | cancel <id> | plan "<request>"
```

## When in doubt

Decide by the table in `PROMPT.md` §3, record an ADR in `DECISIONS.md`, and proceed. Never ask the human; leave notes in `NOTES_FOR_HUMAN.md`.
