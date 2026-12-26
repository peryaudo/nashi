# What a picture of the screen costs

A target's rule, with no oracle behind it: a picture of a screen on which nothing has changed costs little, and so does the
first picture of a scrolled list of decorated rows. No sample of a picture is other than what the drawing gave before these
rules.

## The screen measured

`Tests/NashiBuildTests/SwiftUIUnchangedPicture.swift`: a scroll view of twelve rounded rows of translucent fill, each with an
outline, a shadow, a circle with a letter and two texts, over a full-screen tiled image and a shape with a scalloped edge, at
402 by 874 points and three pixels to a point.

## Profile

Processor time in milliseconds and how often each part ran, of the first `nashi screenshot` after launch and of the next with
nothing changed, built `full`, with timers that were taken out again, at a load of about 90 on 32 processors. A shadow of a
view falls from each of its layers, so the twelve rows make 64 groups.

| Part | First | Second |
|---|---|---|
| Ending a group (a layer with a shadow) on the screen's bitmap | 14722, 64 | 14957, 64 |
| Painting the pictures of shapes and texts | 1217, 71 | none |
| Shadows: reading the alpha, the blur, laying it under | 538, 64 | 555, 64 |
| Putting the pictures of shapes and texts on their groups | 292, 71 | 284, 71 |
| Status bar and home indicator | 260, 1 | 21, 1 |
| The tiled image | 98, 1 | 123, 1 |
| Beginning a group | 50, 64 | 52, 64 |
| Filling layers' backgrounds | 27 | 17 |
| The rest of putting layers together | 11 | 9 |
| Borders of layers | 0, 90 | 0, 90 |
| Groups for opacity | none | none |
| PNG | 413, 1 | 442, 1 |

The scroll view's clip is a rectangle and has no time of its own; it is what made the groups dear. Of the painting, the
coverage of glyph outlines takes about 800 ms and that of the twelve outlines of the rows 285 ms; the fills of the rows and
circles take next to nothing.

In the human's app, with the first change below already made, the screen behind a tab spent most of a second picture's time
on shadows that were blurred again (10 planes, 360 ms of processor time), then on images put on layers, 6 of the screen's
width and 56 small ones (some 250 ms).

## What was made cheaper

The only part above a tenth of the first picture was the ending of groups.

- **Ending a group under a clip.** Under the normal mode a clip and a group's rectangle only choose which pixels of the group
  are laid on the bitmap; their coverage has been applied inside the group. A group under a clip went through every pixel by
  itself. It is now laid on by runs of its rows, as a group without a clip is (`CGContext.endTransparencyLayer`).
- **Finding what casts a shadow.** A clear row of the group is told by one comparison.
- **Keeping shadows.** The last 8 blurred planes were kept, fewer than a screen of decorated rows has, so each picture
  blurred all of them anew.

## What is kept

| What | By | Bound |
|---|---|---|
| The blurred alpha of a layer's shadow | the alpha that casts it, the blur, the offset and where the shadow lies from it; its color is applied after | 64 MiB and 256 planes, the longest unused dropped first |
| The picture of a shape | its path, fill or stroke, color or gradient, region and scale | one for each view that draws a shape, of at most the region the window can show |
| The picture of a text | its text, font, layout, color, lines and scale | 64 MiB for plain texts and as much for gradient ones, then the store starts over |
| The coverage of a curved fill or stroke | its path, rule and bitmap size | 16 MiB and 64 entries |

Everything is found by the inputs that make it, never by what drew it, so a changed color, image, size, appearance or scale
finds nothing kept for its old value. The layers are put together anew for every picture.

With `NASHI_PAINT_COUNTS` in its environment an app writes, after each picture of the screen, how many pictures of shapes and
texts it has painted and shadows it has blurred since it started:
`nashi: painted shapes=N texts=N shadows=N`. `Tests/NashiBuildTests/test_unchanged_picture.py` holds these counts for an
unchanged screen (nothing), after one row has changed color (one shape) and after a scroll by one row (no shape, the four
texts of what comes into view, and the shadows of what was clipped away before), and compares the picture after each change
with that of a process that has kept nothing.

## Reached

The first and second screenshot of the screen measured, in processor seconds, `full` builds without the timers, at loads of
33 to 77:

| | Before | Now | Now against before, PNG (0.43 s) left out of both |
|---|---|---|---|
| First picture | 14.9 | 3.0 | 0.18 |
| Second, nothing changed | 13.4 | 1.2 | 0.06 |

Every sample of the first, the second, the picture with a row changed and the scrolled one is the same as before.

In the human's app the screen behind a tab went from 7.1 to 2.2 s for the first picture and from 7.1 to 1.5 s for the second,
a chat from 2.0 to 1.8 s and from 1.4 to 1.3 s.

## What is left

A second picture spends its time putting layers together (the pictures of shapes and texts, the tiled image, which is
sampled at each picture), laying shadows under 64 groups of the screen's size, and writing the PNG. A frame of a moving canvas
and the PNG are the item `SwiftUI/FrameCostRest`.
