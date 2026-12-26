<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/SymbolImages

## Boxes of drawn symbols

`drawn_box_large_title`, `drawn_box_title_weights`, `drawn_box_resizable_frames` and
`drawn_box_tab_items` record the box of colored pixels of symbols on screen. They have no golden yet:
the drawn result of these cases is open, not verified against the oracle. Nashi's icons keep their own
proportions (ADR-0367), so the box may differ in the direction that does not bound the icon.
