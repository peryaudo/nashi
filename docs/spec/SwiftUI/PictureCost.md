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

### The screen behind a tab of the human's app

The same profile of the screen behind one tab of the human's app, before the clip change and after sampled-image reuse was
added, at loads of 40 to 200. All four columns precede direct image-row replay and the final coverage and tint reuse
changes. Values are processor milliseconds followed by a call count where one was recorded.
"Put on" is an image laid on at its size; a large source has over 500,000 pixels.

| Part | First before | Second before | First after | Second after |
|---|---|---|---|---|
| Ending a group (a layer with a shadow) on the screen's bitmap | 5707, 14 | 5702, 14 | 38, 14 | 41, 14 |
| PNG | 924, 1 | 901, 1 | 929, 1 | 925, 1 |
| Shadows: the blur | 384, 10 | 375, 10 | 266, 10 | none |
| Fills and outlines of shapes, those of layers' backgrounds among them | 355, 102 | 84, 16 | 353, 102 | 86, 16 |
| Images put on, small | 225, 68 | 129, 44 | 241, 68 | 73, 44 |
| Texts painted | 210, 62 | 8, 2 | 204, 62 | 7, 2 |
| Images put on, large | 171, 6 | 112, 4 | 186, 6 | 75, 4 |
| Other pictures painted when read | 84, 37 | none | 87, 37 | none |
| Shadows: reading the alpha and laying it under | 77, 14 | 72, 14 | 63, 14 | 62, 14 |
| Images scaled or tiled | 58, 20 | 52, 20 | 69, 20 | 22, 20 |
| The rest of putting layers together | 27 | 25 | 26 | 23 |
| Clips and masks | 22, 4 | 22, 4 | 22, 4 | 22, 4 |
| Beginning a group | 20, 14 | 11, 14 | 20, 14 | 12, 14 |
| Tinting images | 9, 4 | 10, 4 | 9, 4 | 9, 4 |
| Status bar and home indicator | 3 | 1 | 2 | 1 |
| Groups for opacity | none | none | none | none |

Images put on at their size include those placed a fraction of a pixel off, which are sampled, and so kept, like scaled ones.
The only part above a tenth of the first picture before the changes, the PNG aside, was the ending of groups: 5.7 of 7.2 s. The
next, the blur of shadows, was a twentieth.

## What was made cheaper

The only part above a tenth of the first picture was the ending of groups.

- **Ending a group under a clip.** Under the normal mode a clip and a group's rectangle only choose which pixels of the group
  are laid on the bitmap; their coverage has been applied inside the group. A group under a clip went through every pixel by
  itself. It is now laid on by runs of its rows, as a group without a clip is (`CGContext.endTransparencyLayer`).
- **Finding what casts a shadow.** A clear row of the group is told by one comparison.
- **Keeping shadows.** The last 8 blurred planes were kept, fewer than a screen of decorated rows has, so each picture
  blurred all of them anew.
- **Keeping samples.** An image that is scaled, turned, tiled or placed between pixels was sampled at every picture.

## What is kept

| What | By | Bound |
|---|---|---|
| The blurred alpha of a layer's shadow | the alpha that casts it, the blur, the offset and where the shadow lies from it; its color is applied after | 64 MiB and 256 planes, the longest unused dropped first |
| The picture of a shape | its path, fill or stroke, color or gradient, region and scale | one for each view that draws a shape, of at most the region the window can show |
| The picture of a text | its text, font, layout, color, lines and scale | 64 MiB for plain texts and as much for gradient ones, then the store starts over |
| The coverage of a curved fill or stroke | its path, rule and bitmap size | 16 MiB and 64 entries, up to 4 MiB per mask |
| The result of tinting an image backed by fixed bytes | the source image and resolved sRGB tint, including alpha | 16 MiB of tinted pixels and 128 entries, the longest unused dropped first |
| The samples of an image that a draw scales, turns, tiles, maps or places between pixels | the image's format and bytes, the rectangle, transform, alpha and quality, the coverage and clip over the draw's box, and the parameters of any source map | 64 MiB of samples and key data and 512 entries, the longest unused dropped first |

Everything is found by the inputs that make it, never by what drew it, so a changed color, image, size, appearance or scale
finds nothing kept for its old value. The layers are put together anew for every picture.

With `NASHI_PAINT_COUNTS` in its environment an app writes, after each picture of the screen, how many pictures of shapes and
texts it has painted, shadows it has blurred and image draws it has sampled since it started:
`nashi: painted shapes=N texts=N shadows=N images=N`. `Tests/NashiBuildTests/test_unchanged_picture.py` holds these counts for an unchanged screen (nothing), after one row has
changed color (one shape) and after a scroll by one row (no shape, the four texts of what comes into view, the shadows of
what was clipped away before, and the 24 text pictures that lie between pixels, sampled at their new places), and compares
the picture after each change with the first picture of a fresh process. A changed image must be sampled on the first draw and
reused on an unchanged redraw.

Samples are kept for draws of the normal mode on 8-bit RGBA bitmaps, which the screen and its groups are. Other draws sample
at each picture.

## Reached

Three fresh launches of the fixture on the full build of `fb3937cb91`, with processor seconds measured in the app
process around each screenshot request. The time spent in both libpng write calls was timed and subtracted per request.
Load is the one-minute load average at the start of each request, on 32 processors.

| Run | First load | First total | First PNG | First without PNG | Second load | Second total | Second PNG | Second without PNG |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 131.4 | 3.130 | 0.430 | 2.700 | 127.5 | 1.040 | 0.428 | 0.612 |
| 2 | 127.5 | 3.180 | 0.440 | 2.740 | 123.4 | 1.040 | 0.434 | 0.606 |
| 3 | 119.8 | 3.190 | 0.437 | 2.753 | 116.9 | 1.020 | 0.435 | 0.585 |

The earlier full-build baseline at loads of 34 to 54 was 16.2 processor seconds for each picture, about 15.77 s
after subtracting PNG. The earlier sampled-image build had already reduced these to about 3.07 s and 0.57 s at a
load near 160. The recorded baseline is the comparison because the time spent ending groups alone in the earlier
profile was over 14 s per picture. Main was not rebuilt for a matched-load comparison. The fastest first and
second pictures on the measured tip took 17.1% and 3.7% of the baseline, within the 25% and 10% bounds.

Each run painted 37 shapes and 27 texts, blurred 26 shadows, and sampled 36 image draws on the first picture.
The second added zero in each category and had identical PNG bytes. The earlier baseline comparison found every
sample of the first, second, changed-row and scrolled pictures identical before and after the sampled-image change.

In the human's app the screen behind a tab went from 7.1 s to between 2.2 and 2.6 s for the first picture and from 7.1 to 1.4 s for the
second, with every sample the same. A chat takes 1.8 to 1.9 s and 1.3 to 1.4 s against 2.0 and 1.4 s before; more than half of
each is the PNG. These human-app totals also precede the final changes. The console measures the human's app on
the finished branch.

### The human's app on main

Measured by the console, one run each, full builds, the app with its art, processor seconds of the app process around each
request (PNG included). "Before" is `bbcb78a64d` (2026-12-26, load 60 to 170), "after" is `50e4ad21df` (2026-12-27, load 39 to
92), which holds this item and `SwiftUI/TapUntilRest`.

| Step | Before | After |
|---|---:|---:|
| List behind a tab, first picture | 17.66 | 2.48 |
| The same, unchanged second picture | 15.98 | 1.00 |
| Conversation, first picture | 4.30 | 1.52 |
| The same, unchanged second picture | 3.49 | 0.80 |
| Tap in the full-screen reader until rest (four taps) | 17.90 to 18.32 | 1.68 to 3.36 |
| Picture after an image of the reader changed | 20.30 | 2.42 |

The pictures of the list and of the four reader steps are the same bit for bit as those of `5c7b137d8a`, the main between the
two items. A cold start with its first picture still takes 9.54 s on the title screen, against 1.4 to 2.4 s on the screens
behind it.

## What is left

A second picture spends time putting layers together, laying shadows under groups, filling layer backgrounds and writing the
PNG. At the earlier measurement, rounded fills took 86 ms in the human's app, including rasterizing coverage that exceeded the
former 1 MiB entry limit, and tinting took 9 ms. The 4 MiB entry limit admits a 402 by 874 point coverage mask at 3×. A tint
can be reused while the same source image remains live. Images with callback-backed or mutable data, masks applied to them, or
decode arrays are drawn through the existing tint path each time. A frame of a moving canvas and the PNG are the item
`SwiftUI/FrameCostRest`.

## Seen on the way

`Image(uiImage:).resizable(resizingMode: .tile)` without cap insets is drawn stretched over its frame, not tiled, so the
tiled image of the screen measured is one scaled image. The documentation says that the mode repeats the image; no recording
says what iOS shows ([known gaps](../../known-gaps/SwiftUI/Controls.md)).

## Start and first picture

The console measured 9.54 processor seconds for a cold start through the title screen's first screenshot
with the human app's own art on full build `50e4ad21df`. That reading includes PNG encoding and has no
phase breakdown. It is the cold-start result recorded on main in `a10fa9e147`.

`Tests/NashiBuildTests/SwiftUIFirstPicture.swift` has a poster and twelve smaller pictures, with rounded
clips, a poster shadow, and two text lines. The test generates all thirteen input PNGs and their asset catalog.
It makes the screenshot the first request and checks the app's initialization, body evaluation and appearance
callbacks in order, as well as the work reported for the picture. The recorded image count is Core Graphics
sampled draws. SwiftUI's own asset resampling happens separately.

The full-build baseline at `50e4ad21df` used 32 processors with a one-minute load average of 56.8.
One instrumented first picture used 1.90 processor seconds. The largest measured phase was layer
painting. Times within layout or painting are included in those totals.

| Part | Processor milliseconds | Calls |
|---|---:|---:|
| Process start through entry to main, including loader work | 32 | 1 |
| Evaluation and layout, including asset lookup | 233 | 1 |
| Asset catalog lookup, read and decode | 211 | 13 |
| Decode alone | 195 | 13 |
| Layer painting, including text, shapes, clipping, shadows and images | 1051 | 1 |
| SwiftUI image scaling | 103 | 13 |
| Ending the shadow group | 4 | 1 |
| Status bar and home indicator | 263 | 1 |
| PNG encoding | 306 | 2 |

The fixture runs no animation or Canvas before the first request. Font loading and text and shape
painting were not timed separately. Paint counters reported two text rasters, one shadow blur,
two Core Graphics image samples, and zero SwiftUI shape rasters.

The coverage rasterizer copies finished rows of tiles into the bitmap. A uniformly covered tile can
write its constant rows directly, and an empty tile needs no write. The scale of the FreeType span grid
is a power of two, so shifting a clipped span's coordinates gives the same device pixel indices as
division. Both changes keep the sample positions and the coverage calculation.
Rectangular coverage copies the horizontal samples directly on rows with full vertical coverage.
For an axis-aligned image on an RGBA bitmap, the sampler prepares rows and columns only within the
same conservative device-pixel bounds already used by the general image draw. The coverage and
clip still choose which pixels receive those samples.

The comparison rebuilt Core Graphics from the item base and ran the same full-build fixture with
the old and new library in turn, three times each. The process clock includes launch and the
first screenshot. Load is the one-minute average at the first screenshot request on 32 processors.

| Run | Load before | CPU before | Without PNG | Load after | CPU after | Without PNG |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 242.8 | 2.010 s | 1.686 s | 293.1 | 1.970 s | 1.648 s |
| 2 | 324.2 | 2.050 s | 1.731 s | 344.6 | 1.970 s | 1.644 s |
| 3 | 343.9 | 1.910 s | 1.606 s | 314.3 | 1.860 s | 1.559 s |

All six pictures were byte-for-byte identical, with the same callback order and paint counts.
The best runs saved 47 ms excluding PNG, about 3%. A third of the baseline would be 0.535 s
excluding PNG. Layer painting is the largest phase identified in the baseline, at 1.051 s.
It includes 0.103 s of image scaling, leaving about 0.948 s of other layer work. The measured
changes recover only a small part of that cost.

The generated screen is less costly than the private title screen. A fresh profile of the
private title screen could not run in this item worktree. The app build stopped on a
`_FoundationCShims/NashiFormatterTypes.h` lookup, and this worktree began before the HEIC reader
for the supplied art reached main. The console's 9.54 s remains the available full-build total.
