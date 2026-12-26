<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/Runs

- 2026-12-26 (spec): run delegates (`CTRunDelegate`, `kCTRunDelegateAttributeName`) are a type of their own and
  are not part of this area.
- 2026-12-26 (spec): the page of `CTRun` also lists `CTLineGetBoundsWithOptions`, which belongs to
  `CoreText/LinePositions`.
- 2026-12-26 (spec): the raw values of `CTRunStatus` and the splitting of lines into runs have no documentation;
  they are open points of the memo for the oracle. Vertical text is not specified.
