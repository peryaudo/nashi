<!-- SPDX-License-Identifier: Apache-2.0 -->
# What a screen without motion costs

Nashi's own behavior; no Apple API behavior is defined here. The bound: from the start of the process to
the first `nashi tree`, and from a tap to its answer, at most 10 s of processor time each in a `full`
build, on the two screens of `Tests/NashiBuildTests/SwiftUIStillScreens.swift`
(`Tests/NashiBuildTests/test_still_screen_cost.py`). The tests also hold the first `tree` of a third
screen, of texts of several styles, to the same bound.

## What is kept, and what waits

- `Text.layout` answers are kept by every input (text, font, the size its tracking is for, face, offer,
  alignment, direction, the text's modifiers), and a line's width by its text, font and face
  (`Sources/SwiftUI/TextCache.swift`), in the one store of plain layouts. How the lines of a text are found
  is that of [TextLineBreaks](../SwiftUI/TextLineBreaks.md).
- A face is asked once whether it serves a character its own glyphs do not spell.
- The pictures of texts, shapes, gradients and resampled images are painted when a layer's `contents`
  are first read, so a `tree` paints none of them. Shadows, clips and compositing were already work of
  the reader of a picture.
- A text of several styles keeps its layout by its runs and the offer, and its picture by that layout and
  the colors its runs have where it is painted (`Sources/SwiftUI/TextContents.swift`).
- A text's picture is kept by its inputs, lines under and through it included, and so is its picture
  painted over with a gradient; a resampled image is kept by its view, as before; the picture of a shape,
  a gradient view or a button's platter is kept by its node.
- A trap met only while painting now ends the app at the first reading of a picture, not at the layout.
- Each pass still walks the views of the whole screen. A change of one letter measures the new beginnings
  of the text and paints nothing until a picture is read.

## Profile

Processor time on a 32-thread x86-64 host under other work, `full` build, app built by `nashi build`.
The "before" columns were taken before `SwiftUI/TextLineBreaks` changed how lines are found, which the
time for finding and measuring lines depends on; they show the order of the parts, not today's cost.
The parts are of a 20 ms sampler's stacks, so their sum is near the total and not equal to it; "other"
holds view building and stacks that could not be unwound.

| Part, seconds | First screen before | Tap on the page before |
|---|---|---|
| Painting texts | 9.3 | 241.5 |
| Finding lines and measuring text | 37.6 | 8.6 |
| Resampling images | 2.3 | 4.5 |
| Gradient and shape pictures | 0.5 | 0.2 |
| Reading PNG files | 0.1 | 0.1 |
| Other | 11.2 | 27.8 |
| Total from `/proc` (not the sum of the sampler) | 60.7 | 266 |

| Times run, before | First screen | Tap on the page |
|---|---|---|
| Layout passes | 1 | 147 |
| Bodies | 1 | 126 of the page, 142 of the mark |
| `Text.layout` calls (distinct inputs) | 1418 (60) | 1734 (469) |
| Text pictures | 9 | 144 |
| Image resamplings | 2 | 2 |
| Gradient pictures, shape pictures | 4, 1 | 0, 144 |

With the change, on the line finding of `SwiftUI/TextLineBreaks`, the first screen takes 0.6 s, the screen
of texts of several styles 0.2 s and the tap 2.0 s (three runs each, at a load of 50 to 55), with 126
bodies of the page and 142 of the mark as before. No pass changed nothing, so none was left out. The bound
needs nothing of `SwiftUI/FrameCost`.

A first `screenshot` now does the painting, which took about 22 s of processor time on the first screen
before the change of line finding; the CLI waits 120 s for it. Painting itself is as slow as before.
