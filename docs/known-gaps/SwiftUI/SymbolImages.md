<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/SymbolImages

## Boxes of drawn symbols

`drawn_box_large_title`, `drawn_box_title_weights`, `drawn_box_resizable_frames` and
`drawn_box_tab_items` record the box of colored pixels of symbols on screen and stay failing. The
table gives simulator / Nashi as x, y, width, height in points.

| Probe, record | Simulator | Nashi |
|---|---|---|
| large_title, `heart.fill` | 48.67, 34.67, 33, 30.67 | 48.33, 35.33, 33.33, 29.33 |
| large_title, `speaker.wave.2` and `.fill` | 46.33, 35.33, 37.33, 29.33 | 49, 35.33, 32, 29.33 |
| large_title, `speaker.wave.3` and `.fill` | 42.67, 34, 44.67, 32.33 | 47.33, 34, 35.33, 32.33 |
| title_weights, ultraLight | 52, 38.33, 26, 23.33 | 52, 39, 26, 22 |
| title_weights, thin | 51.67, 38.33, 26.33, 23.67 | 51.67, 38.67, 26.67, 22.67 |
| title_weights, light | 51.33, 37.67, 27, 24.67 | 51.33, 38.33, 27.33, 23.33 |
| title_weights, regular | 51, 37.33, 27.67, 25.33 | 51.33, 38, 27.33, 24 |
| title_weights, medium | 51, 37.33, 28, 25.67 | 51, 37.67, 28, 24.67 |
| title_weights, semibold | 50.67, 37, 28.33, 26 | 51, 37.33, 28, 25.33 |
| title_weights, bold | 50.33, 36.67, 29, 26.67 | 50.67, 37, 28.67, 25.67 |
| title_weights, heavy | 50.33, 36.33, 29.33, 27.33 | 50, 37, 30, 26 |
| title_weights, black | 50, 36, 30, 28 | 50, 36.67, 30, 26.67 |
| resizable_frames, `heart.fill` 80x80 | 25, 10, 79.33, 79.67 | 25, 12, 80, 76 |
| resizable_frames, `heart.fill` 120x60 | 5, 20, 119, 60 | 5, 21.33, 120, 57.33 |
| resizable_frames, `bell.badge` 80x80 | 25, 15, 78.33, 74 | 29.33, 15.67, 71.33, 74.33 |
| resizable_frames, `bell.badge` 120x60 | 5, 23.67, 117.67, 55.67 | 11.67, 24, 106.67, 56 |
| resizable_frames, square 80x80 | 25, 10, 80, 80 | 25, 10, 80, 80 |
| resizable_frames, square 120x60 | 5, 20, 119.67, 60 | 5, 20, 120, 60 |
| tab_items, selected | 146.67, 77.67, 22.67, 21 | 146.33, 78, 23.33, 20 |
| tab_items, other | 233, 76.33, 21.67, 23.67 | 234.33, 76.67, 19.67, 24.33 |

Nashi's icons are another set's and keep their own proportions, scaled by one factor to fit the
recorded box (ADR-0367), so the direction that does not bound an icon differs. The set has no
speaker with three waves. The heavy title differs by 0.67 point in the bounding direction, two
pixels at the scale of 3: its box comes from the rule between recorded sizes and weights
(`UIKit/SymbolLookup`).

## Frames and accessibility

These failed before the bitmaps of symbols were bounded and are not in the passing list. Values are
the first that differs, simulator / Nashi.

| Probe | Difference |
|---|---|
| `accessibility_symbol_images` | does not build: `NSObject` has no `accessibilityElementCount()` and no `accessibilityElement(at:)` |
| `font_bold_modifiers` | `frames.fontBold[0]` 178.17 / 177.33 |
| `font_system_weights` | `frames.black[1]` 669.83 / 670.17 |
| `image_scale_with_font` | `frames.small[3]` 48.33 / 48.67 |
| `size_category_small_category` | `frames.large[2]` 25.67 / 25.33 |
