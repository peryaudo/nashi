<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/Runs

- 2026-12-26 (spec): run delegates (`CTRunDelegate`, `kCTRunDelegateAttributeName`) are a type of their own and
  are not part of this area.
- 2026-12-26 (spec): the page of `CTRun` also lists `CTLineGetBoundsWithOptions`, which belongs to
  `CoreText/LinePositions`.
- 2026-12-26 (spec): vertical text is not specified.

Public probes left failing:
- `attributes_uikit_font`: the oracle records that the font of a run is a `UIFont` (and casts to `CTFont`), for a
  `UIFont` and for a `CTFont` in the string; the target answers a `CTFont`, which is no `UIFont`. It waits for the
  two to be one class, as they are bridged on iOS. Keys, names and sizes agree; `attributes_own_and_missing`
  judges those.
- `fallback_run_fonts`, `fallback_run_structure`: font fallback for characters a registered font lacks
  ([LineMeasure gaps](LineMeasure.md)). The oracle's faces are HiraginoSans-W3 and -W6 and Menlo-Regular, which
  the target does not have; creating the line traps.
- `removed_hyphen_selector`: only its last case, "ab" U+FE0F. The oracle records a second run for "b" in
  Helvetica; the target traps in `CTLineGetGlyphRuns`, for one input does not say which characters and selectors
  substitute a font. The other cases agree when the trap is lifted.

Also open: `CTLineDraw` shapes a line of mixed directions as one and does not reorder it, unlike the runs.
