# BACKLOG

Input of `tools/next-work`. One item per line, in priority order:
`- [ ] <kind> <id> [after=<id>,...] -- <one-sentence goal>`; a stuck item is `- [!] ... -- stuck: <reason>`.
Only live work is here: a finished item's line is deleted, and an `after=` id is satisfied once its
line is gone. A completed milestone is one line under "Completed milestones". Other lines are ignored.

## Completed milestones: M0, M1, M2, M3

- M0 Bootstrap: complete 2026-11-23, ADR-0010
- M1 Judges and oracle infrastructure: complete 2026-11-25, ADR-0023
- M2 Toolchain and ObjC runtime: complete 2026-11-28, ADR-0037
- M3 Combine: complete 2026-12-07, ADR-0066

- [!] fix harness/typeindex-never-implemented -- `tools/api-coverage` and `tools/api-usage/coverage` count no entry whose area is `<Module>/TypeIndex` as implemented, whether or not that area is listed in `conformance/TARGET_AREAS.txt`, with a test of a listed TypeIndex area whose compile probe passes, and the figures both print for main as it is do not change. -- stuck: The two requirements conflict. Excluding the 72 TypeIndex entries currently counted as covered reduces Foundation coverage from 88.3% to 87.3%. No probe can resolve this conflict.
- [ ] fix harness/apple-icu-locales-data -- The files of the pinned Apple ICU tag that hold each locale's list patterns and number symbols (`icu4c/source/data/locales` in ICU's layout) are vendored unmodified under `ThirdParty/icu/LocaleData` with their notice and are readable to Foundation the way the `unit` and `rbnf` data are, and no existing call returns a different value because they are there.
- [ ] area Foundation/ByteOrder -- The documented byte-order functions and types of Foundation (`NSHostByteOrder`, the `NSSwap...` integer, float and double functions, the host and swapped conversions, `NSSwappedFloat`, `NSSwappedDouble`) are implemented on the target with probes of their values, and their `api-docs` entries are in this area.
- [ ] fix Foundation/TypeIndexOnTarget after=harness/typeindex-never-implemented,Foundation/ByteOrder -- `Foundation/TypeIndex` is listed in `conformance/TARGET_AREAS.txt` and its public probes are judged on the target: every top-level name they compile is declared under `Sources/Foundation` with the kind its documentation page gives, what is not implemented traps through `nashiUnimplemented`, no probe in `conformance/PASSING.txt` fails, and a name that cannot be declared on the target is named with its reason in `docs/known-gaps.md`.
- [ ] fix Foundation/DateComponentsFormatterLists after=harness/apple-icu-locales-data -- `DateComponentsFormatter` takes list patterns, number grouping and digits from the vendored Apple ICU locale data where they differ from the toolchain's ICU, so that the failing public probes listed under its heading in `docs/known-gaps.md` pass or each one left is named there with the cause of its difference, and no table recorded from the oracle enters `Sources/`.
- [ ] fix harness/api-coverage-report -- `docs/api-coverage.md`, produced by a command the nightly runs after it updates `conformance/PASSING.txt` and never by hand, gives for each Nashi module the share of the top 95% of `api-usage` by cumulative reference count that is implemented and lists every unimplemented row with its reference count and cause, and a test covers the report on a small fixture.
- [ ] fix harness/status-explained-quarantine -- `tools/dispatch status` shows a quarantined or varying area all of whose remaining probes a landed repair has explained as explained, and only an area with a probe the repair tool still calls actionable as lacking its backlog line.
