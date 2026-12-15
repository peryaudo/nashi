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

- [ ] area Foundation/NSPredicate after=Foundation/KVC,harness/bridge-stand-in-derived,harness/probe-build-cap,harness/flows-python,Foundation/BridgeTestsBuild,harness/oracle-forget-reason,harness/holdout-name-retry,harness/holdout-open-withheld,harness/unmet-or-finding,harness/review-loop-ends,harness/holdout-text-withheld,harness/holdout-collision-to-author -- `NSPredicate` (format strings with arguments, `NSComparisonPredicate` and `NSCompoundPredicate` with their initializers, `evaluate(with:)`, filtering of arrays and sets) and `NSExpression` as far as the format needs it have a memo, probes and goldens, are implemented under `Sources/Foundation/`, and the area is listed in `conformance/TARGET_AREAS.txt` with its public probes passing on the target, except that the hierarchy of uniform type identifiers is not this area's (ADR-0211): `UTI-EQUALS` and `UTI-CONFORMS-TO` parse and evaluate identical identifiers as the goldens show, a conformance between two different identifiers is `nashiUnimplemented("NSPredicate.UTI-CONFORMS-TO")`, the memo asks for no record of the system's declared types and keeps only the few pairs already probed, no table of types is written under `Sources/`, and the probes of different identifiers stay failing, unskipped and unedited, and are named in `docs/known-gaps.md` under the area.
- [ ] fix Foundation/NSPredicateTypeConformance after=Foundation/NSPredicate,Foundation/NSItemProvider -- `UTI-CONFORMS-TO` in `NSPredicate` answers a conformance between two different identifiers from the registry of declared types that `Foundation/NSItemProvider` brought under `Sources/Foundation/`, an identifier outside it as the goldens show for an undeclared one, the trap `nashiUnimplemented("NSPredicate.UTI-CONFORMS-TO")` is gone, the area's probes of different identifiers pass on the target, and their entry leaves `docs/known-gaps.md` (ADR-0223).
- [ ] fix harness/preland-holdout-names after=harness/holdout-collision-to-author -- A change whose added lines name a holdout probe is caught before the long landing check: `harness/preland-lints` runs `harness/holdout-names-check` on the item's tree with the other quick lints, its failure takes the same routes as the failure of that lint inside `harness/land` (the probe author, sealed, for the item's own area; the file's owner otherwise), and `make check` still runs the lint unchanged; a test asserts that a tree with such a line fails `harness/preland-lints` with the lint's area-only output and that a tree without one passes.
