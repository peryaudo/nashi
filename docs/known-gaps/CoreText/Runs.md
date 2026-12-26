<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/Runs

- 2026-12-26 (spec): run delegates (`CTRunDelegate`, `kCTRunDelegateAttributeName`) are a type of their own and
  are not part of this area.
- 2026-12-26 (spec): the page of `CTRun` also lists `CTLineGetBoundsWithOptions`, which belongs to
  `CoreText/LinePositions`.
- 2026-12-26 (spec): vertical text is not specified.

Public probes left failing:
- `attributes_uikit_font`: the oracle records that the font of a run is a `UIFont` (and casts to `CTFont`), for a
  `UIFont` and for a `CTFont` in the string; the target answers a `CTFont`, which is no `UIFont`. Keys, names and
  sizes agree; `attributes_own_and_missing` judges those. It waits for `CoreText/FontClass`, which makes the two
  one class after `harness/coretext-before-uikit` lets `UIKit` import `CoreText`.
- `fallback_run_fonts`, `fallback_run_structure`: font fallback for characters a registered font lacks
  ([LineMeasure gaps](LineMeasure.md)). The oracle's faces are HiraginoSans-W3 and -W6 and Menlo-Regular, which
  the target does not have; creating the line traps. `fallback_run_fonts` also holds two such cases for
  `CTLineGetGlyphRuns`: `selectorSymbol`, U+263A U+FE0F, where the oracle records glyph 190 of AppleColorEmoji,
  advance 32 at 32 points, and `joinerTab`, "m" U+200D tab "n" in BIZ UDGothic Bold, where it records a first
  run of glyph 80 in Menlo-Bold, advance 21.673828 at 36 points. The target has neither font.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTRunLayout.swift`:197: `CTLineGetGlyphRuns` and `CTLineDraw` of a line that holds a tab and also a line separator (for example "a\tb\n") trap; the runs of such a line are not recorded.
