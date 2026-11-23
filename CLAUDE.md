# CLAUDE.md — Nashi

Nashi is a compatibility layer that builds iOS app source on Linux and runs, operates, and tests it headlessly.
It reimplements Apple's frameworks from official documentation and oracle observation only; correctness means matching the iOS simulator's public-API behavior numerically.

## Constraints (absolute; the section number in PROMPT.md is authoritative)

- [§2.1.1] Never disassemble or decompile Apple binaries, look at private symbols or headers, or implement or call non-public APIs.
- [§2.1.2] Never open, search, or copy SDK headers, `.swiftinterface`, or `.tbd` files; never run `symbolgraph-extract`, `swift-api-digester`, `nm`, `otool`, `strings` on the SDK or simulator runtime.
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
- [§2.2.3] Adopt only allowlisted licenses: Apache-2.0, MIT, BSD-2/3-Clause, ISC, zlib, libpng, IJG, FTL, Unicode/ICU, BSL-1.0, public-domain equivalents.
- [§2.2.4] MPL-2.0 only unmodified and file-separated; LGPL only dynamically linked and for optional features; APSL 2.0 only Apple's official OSS, isolated in its own directory and library.
- [§2.2.5] Never use GPL, AGPL, SSPL, non-commercial, or unknown-license code; never bundle patent-royalty codecs (record them in `docs/known-gaps.md`).
- [§2.2.6] Select dependencies that are allowlisted, widely used, maintained, build on Linux x86_64 and arm64, need no network at runtime; record the choice in an ADR.
- [§2.2.7] Incorporate dependencies via `pkg-config` or version-pinned `ThirdParty/<name>/` with the license file; record each in `THIRD_PARTY_NOTICES.md` and `NOTICE`.
- [§2.2.8] Apple's official OSS and the official Swift toolchain with its dependencies may be used.
- [§2.2.9] Tools under `tools/` and test-only comparison aids may use common OSS of any license; test fonts must be OFL.
- [§2.3.1] Never write special-case branches to pass tests; nothing under `Sources/` may depend on probe names, golden values, or test inputs.
- [§2.3.2] Unimplemented APIs get a declaration whose body is `nashiUnimplemented()`; never write silent or arbitrary-value stubs (only the §8 L6 fakes are exempt).
- [§2.3.3] Never rewrite probes or goldens to fit the implementation; only an oracle re-run updates a golden; delete or skip probes only under the §7.2 quarantine rules.
- [§2.3.4] Never merge a change that makes a probe listed in `conformance/PASSING.txt` fail.
- [§2.3.5] Never justify a workaround with a long excuse comment.
- [§2.4.1] Never publish the repository, push anywhere, create issues or PRs, publish packages, or send email or posts.
- [§2.4.2] On `ORACLE_HOST`, change nothing but the working directory and the simulator; never install, update, or accept agreements.
- [§2.4.3] Never run `git stash`, `git reset --hard`, `git clean`, force push, or history rewrites; commit only files you changed, by explicit path.
- [§2.4.4] Use builds and the oracle only through their gateways (build daemon, oracle daemon).
- [§2.4.5] Never modify `PROMPT.md`.

## Parallel work (§4.5)

- Edit only the files the workflow assigned to you, inside your shard's worktree; never create your own worktree.
- Commit with `git commit -m "[M<n>][<module>] <description>" -- <paths>`; never `git add -A`, `git add .`, or `git commit -a`.
- Never run `swift build`/`swift test` yourself: request the shard's build daemon. Never use `ssh`/`scp`/`rsync`: queue oracle work.
- Merges into main go only through the merge queue. Workers never edit `CLAUDE.md` or `RULEBOOK.md`; only critical-path roles edit `.claude/` or `harness/`.

## Reading per role

- Everyone: `RULEBOOK.md`.
- Supervisor: all of `PROMPT.md`, then `PROMPT_AMENDMENTS.md`, then `PROGRESS.md`.
- Spec/Probe author: `PROMPT.md` §7.1 and §7.5–7.6. Do not read implementation code.
- Implementer: `PROMPT.md` §2.3 and §7.6. Do not read `conformance/holdout/` or `conformance/goldens/_holdout/`.
- Reviewer: `PROMPT.md` §2.3 and §4.4. Read only the diff; do not fix.

## Commands

```
make check                               # all judges: lint, license, hooks, unit tests
make conform FILTER=<Module>/<Area>      # compare probes against goldens
make conform HOLDOUT=1 FILTER=<...>      # fixer only
harness/build-request [--test] [<target>]  # build via the shard's build daemon; prints diagnostics
harness/oracle-request <probe-id>...     # queue probes for the oracle daemon; waits for goldens
harness/merge-request                    # submit this shard's commits to the merge queue
tools/next-work                          # work list for the current milestone (JSON)
```

## When in doubt

Decide by the table in `PROMPT.md` §3, record an ADR in `DECISIONS.md`, and proceed. Never ask the human; leave notes in `NOTES_FOR_HUMAN.md`.
