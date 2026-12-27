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

The still fixture runs zero animation and Canvas frames before the first request. Font loading and text and shape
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

### Inside the fixture’s first picture

A further full-build run of the generated screen with the original first-picture
changes used 1.930 processor seconds at a load of 48.7. Timers around the public
layer render and the drawing routines recorded the following inclusive times.

| Part | Processor milliseconds | Calls |
|---|---:|---:|
| Layer tree painting | 1052.538 | 1 |
| Gaussian convolution of the shadow’s alpha plane | 654.635 | 1 |
| Glyph outlines painted, including the clock | 87.718 | 3 |
| Calls to `CGContext.fillPath(using:)` across module boundaries | 12.480 | 5 |
| Font file mappings | 0.021 | 2 |
| PNG encoding | 328.380 | 2 |

The clock and status shapes are outside the layer tree. Glyph and path
measurements cover drawing calls. Font mappings measure the mapping operation.

### Faster filtering of the shadow’s alpha plane

The horizontal pass accumulates eight adjacent interior samples together.
At the two ends of a row it uses the scalar pass and its existing edge rule.
The vertical pass reads eight neighboring columns into a strip before writing
them back. Each lane adds the same taps in the same order as the scalar
filter. The comparison covered 1,056,783 floating-point samples, including
rows with scalar tails, single-pixel axes, and clamped edge taps. Every
sample had identical bits.

The old and new full Core Graphics libraries ran against the same generated
screen in turn. Both use the earlier image and coverage changes. The load
is the one-minute average at the first request on 32 processors.

| Run | Load before | Without PNG before | Alpha blur before | Load after | Without PNG after | Alpha blur after |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 77.2 | 1.658 s | 0.689 s | 74.6 | 1.070 s | 0.108 s |
| 2 | 72.8 | 1.638 s | 0.679 s | 69.5 | 1.063 s | 0.109 s |
| 3 | 67.3 | 1.615 s | 0.672 s | 70.4 | 1.029 s | 0.097 s |

The best first picture excluding PNG fell from 1.615 to 1.029 processor
seconds, a saving of 36%. The launch callbacks, paint counts and PNG bytes
agreed in all six runs. The 0.535 s bound is still out of reach. The fastest
new picture spent 0.467 s painting the layer tree, including 0.097 s in the
alpha filter, and 0.562 s elsewhere.

### Generated animated title screen

The moving fixture uses a larger generated art catalog and a backdrop
with two independently moving fields of light drawn with `TimelineView`
and `Canvas`. The work-count test holds the initializer, body and
appearance callback sequence, 150 Canvas draws, and the same
first-picture paint counts as the still screen. The private title screen
draws 151 Canvas frames.

The alternating trials switch between the original and optimized full
Core Graphics libraries, with the same app source, build options and
other libraries in each pair. Load is the one-minute average at the
screenshot request.

| Run | Load before | CPU before | Without PNG | Load after | CPU after | Without PNG |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 58.0 | 10.010 s | 9.152 s | 60.6 | 9.150 s | 8.289 s |
| 2 | 58.5 | 8.370 s | 7.667 s | 50.9 | 7.040 s | 6.378 s |
| 3 | 45.2 | 6.910 s | 6.257 s | 39.9 | 10.240 s | 9.325 s |
| 4 | 41.5 | 8.100 s | 7.408 s | 41.0 | 7.890 s | 7.168 s |
| 5 | 38.0 | 8.630 s | 7.920 s | 34.6 | 9.860 s | 8.942 s |
| 6 | 37.5 | 11.450 s | 10.469 s | 42.5 | 10.940 s | 9.992 s |

All twelve pictures were byte-for-byte identical. Pairs 4–6 were run
with no other test from this item active. Their best totals without PNG
were 7.408 s before and 7.168 s after. Across both sets the best totals
without PNG were 6.257 s before and 6.378 s after. One third of the
baseline is 2.086 s. In every pair the shadow’s alpha filter took less
time, at 350–708 ms before and 67–107 ms after. The elapsed processor
time outside layer painting varied enough to obscure that gain in the
overall minimum.

In a separately instrumented after run at load 49.4, the fixture took
10.180 processor seconds. It performed 150 evaluations and layouts
(6.767 s inclusive), 150 Canvas draws (4.641 s), 13 image decodes
(0.972 s) and 13 scalings (0.311 s). Two font face initializations took
0.262 ms. Two text rasters took 81.2 ms. Layer tree painting took 1.890 s,
including 101 ms of shadow filtering and 3.9 ms for ending a transparency
group. System chrome took 264.6 ms and two PNG writes took 922.3 ms.
Compared with the private title screen’s detailed run, evaluation and
layout cost 6.767 versus 6.880 s. The fixture spends more time on Canvas
and less on image scaling.

### Private title screen on the rebased build

These are fresh launches with the original art, using the full build rebased onto
`97c3eeefcc`. An explicit Clang include path for the staged Foundation headers
let the app build. The same app executable and all other libraries were used
in both columns. The before library has main’s Core Graphics source. The
after library has both first-picture changes.

| Run | Load before | CPU before | PNG before | Load after | CPU after | PNG after |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 61.0 | 11.12 s | 1.172 s | 65.1 | 10.79 s | 1.194 s |
| 2 | 68.0 | 11.07 s | 1.213 s | 65.1 | 10.71 s | 1.215 s |
| 3 | 59.9 | 11.29 s | 1.195 s | 57.6 | 8.99 s | 1.207 s |

Each of the three paired screenshots agreed byte for byte, and each pair
wrote the same startup log. The first picture used two shape rasters, two
text rasters, five shadow blurs, and three Core Graphics image samplings
in each run. The five alpha blurs took 441 to 469 ms before and 50 to 72 ms
after. The first two pairs saved 0.33 to 0.36 s in total. The best after
run saved 2.08 s against the best before run. That run also had a lower
load and spent about 0.60 s less in layer painting beyond the timed
alpha filters than the other after runs.

A separate run with timers in the rebased SwiftUI, UIKit and font libraries
used 11.38 processor seconds at a one-minute load of 59.6. It used the
scalar alpha filter. These times are inclusive. A frame can evaluate and
lay out views, draw a Canvas, or both, and image scaling and rasterization
can occur during layer tree painting.

| Part | Processor milliseconds | Calls |
|---|---:|---:|
| Process start through entry to `main`, including framework loading | 41.8 | 1 |
| Font face initialization | 0.4 | 3 |
| Evaluation and layout | 6880.4 | 452 |
| Animation driver drawing | 1921.3 | 300 |
| Canvas drawing | 3797.1 | 151 |
| Image file read through `UIImage(contentsOfFile:)` | 0.4 | 1 |
| UIImage decoding | 176.4 | 3 |
| HEIC pixel decode, within decoding | 109.7 | 1 |
| SwiftUI image scaling | 1449.8 | 3 |
| Alpha filters | 451.9 | 5 |
| SwiftUI shape rasterization | 71.4 | 2 |
| SwiftUI text rasterization | 21.9 | 2 |
| Layer tree painting | 2360.8 | 1 |
| Status bar and home indicator | 268.5 | 1 |
| PNG encoding | 1210.5 | 2 |

Evaluation and layout were the largest measured phase. Canvas draws
accounted for 3.80 s before the first screenshot answered. Together with
the animation driver counts these timings explain why a faster shadow
filter leaves several seconds of startup work. `SwiftUI/FrameCostRest`
covers the cost of a moving Canvas frame and PNG encoding.

A profiling run with the vector filter and a group timer took 8.42
processor seconds at load 32.4. It ended eight transparency groups in
10.7 ms. The 151 Canvas draws took 2.90 s within 5.19 s of
evaluation and layout. Image scaling took 0.999 s, layer tree painting
took 1.435 s, and the two PNG writes took 1.142 s. The five alpha filters
took 53.3 ms within layer painting.

### Title screen fixture by part

`Tests/NashiBuildTests/SwiftUICostByParts.swift` uses generated pictures.
A shadowed lantern changes its offset and a caption on a capsule changes
its opacity over the full-screen picture. At each date of a 30 Hz
timeline, the Canvas fills 52 ellipses and strokes 26. Their positions and
diameters change with the date. A state pass that renders the same date
again uses a slightly different diameter, so each stroke needs a fresh
one-pixel trial. The private title screen measurements above provide the
comparison counts of 452 passes, 300 animation steps, 151 renderer calls
and three pictures scaled.

The following command measures three fresh runs on the full build.

```sh
NASHI_BUILD_KIND=full NASHI_MEASURE_COST_FIXTURE=1 make test \
  ONLY=test_cost_by_parts.CostByPartsTests.test_title_reports_exclusive_costs_without_changing_the_session
```

The fixture separates launch through the first clock answer, a tap and
the first screenshot. Each interval includes the CLI's clock requests
for that operation. The timers in
[`NASHI_COST_PARTS`](../nashi/CostByParts.md) report exclusive processor
time.

Each part cell gives CPU milliseconds and calls for that interval. A dash
means zero CPU and zero calls. Deferred drawing can spend CPU in the
picture interval even though its calls were made earlier.

| Part | Launch 1 | Launch 2 | Launch 3 | Tap 3 | Picture 3 |
|---|---:|---:|---:|---:|---:|
| One-minute load | 95.01 | 105.42 | 181.29 | 244.92 | 252.01 |
| `startup` | 31.6 / 1 | 34.8 / 1 | 32.4 / 1 | — | — |
| `bodies` | 0.7 / 3 | 0.7 / 3 | 0.7 / 3 | 0.2 / 1 | — |
| `canvas` | 83.2 / 152 | 85.1 / 152 | 110.8 / 152 | 108.1 / 151 | — |
| `timeline` | 4.4 / 151 | 5.3 / 151 | 5.8 / 151 | 5.7 / 151 | — |
| `passInitial` | 0.5 / 1 | 0.5 / 1 | 0.5 / 1 | — | — |
| `passState` | 0.3 / 1 | 0.2 / 1 | 0.2 / 1 | 0.2 / 1 | — |
| `passTimeline` | 24.7 / 149 | 28.0 / 149 | 36.0 / 149 | 36.0 / 150 | — |
| `passOffset` | 42.6 / 300 | 49.0 / 300 | 62.7 / 300 | 60.7 / 300 | — |
| `passLayout` | 0.1 / 1 | 0.1 / 1 | 0.2 / 1 | — | — |
| `animationSteps` | 69.9 / 300 | 70.4 / 300 | 93.5 / 300 | 93.6 / 300 | — |
| `layout` | 807.8 / 452 | 824.5 / 452 | 1013.2 / 452 | 981.2 / 451 | — |
| `textMeasure` | 7.4 / 1808 | 7.5 / 1808 | 8.5 / 1808 | 8.3 / 1804 | — |
| `textLayout` | 22.9 / 2712 | 23.3 / 2712 | 30.0 / 2712 | 28.3 / 2706 | — |
| `graphicsFill` | 60.0 / 7904 | 60.7 / 7904 | 70.0 / 7904 | 68.0 / 7852 | 9.3 / 0 |
| `graphicsStroke` | 84.1 / 3952 | 86.0 / 3952 | 113.9 / 3952 | 111.8 / 3926 | 224.6 / 0 |
| `trialStroke` | 3170.4 / 3952 | 3176.9 / 3952 | 3251.7 / 3952 | 3242.4 / 3926 | — |
| `imageDecode` | 14.9 / 2 | 14.7 / 2 | 16.1 / 2 | — | — |
| `imageScale` | — | — | — | — | 100.4 / 4 |
| `paintShapes` | — | — | — | — | 29.4 / 1 |
| `paintTexts` | — | — | — | — | 9.8 / 1 |
| `paintImages` | — | — | — | — | 51.0 / 5 |
| `paintShadows` | — | — | — | — | 69.6 / 1 |
| `paintGroups` | — | — | — | — | 11.9 / 3 |
| `statusBar` | — | — | — | — | 110.3 / 1 |
| `png` | — | — | — | — | 431.5 / 1 |
| `rest` | 263.9 / 0 | 265.5 / 0 | 356.2 / 0 | 363.5 / 0 | 76.5 / 0 |
| Process CPU (ms) | 4689.4 | 4733.0 | 5202.2 | 5107.8 | 1124.2 |

Across launch, tap and picture in run 3, the five largest parts were
`trialStroke` (6494.1 ms), `layout` (1994.4 ms), `rest` (796.1 ms), `graphicsStroke` (450.2 ms),
and `png` (431.5 ms). The fixture made 152 renderer
calls at launch across 151 timeline content evaluations. The tap interval
had 151 renderer calls. The 3,952 launch trials and 3,926 tap trials match
one trial per stroke.

### Moving fixture on main

A separate full-build profile at a one-minute load of 60.4 used main's
implementations with processor-time instrumentation. The fixture used
11.960 processor seconds and gave the same picture and callbacks as the
paired runs. These intervals are inclusive. In particular, Canvas calls
run inside evaluation and layout, and several raster operations run
inside layer painting. The startup interval includes the dynamic loader
and framework initialization before entry to `main`.

| Work | Processor milliseconds | Calls |
|---|---:|---:|
| Process start through entry to `main` | 33.3 | 1 |
| Font file mapping | 0.020 | 2 |
| Font face initialization | 0.311 | 2 |
| Evaluation and layout | 7800.1 | 150 |
| Canvas drawing | 5312.5 | 150 |
| UIImage decoding | 1170.3 | 13 |
| PNG asset decode, inside UIImage decoding | 618.7 | 13 |
| SwiftUI image scaling | 326.3 | 13 |
| Layer tree painting | 2525.5 | 1 |
| Shadow alpha filtering | 679.7 | 1 |
| Ending transparency groups | 3.6 | 1 |
| SwiftUI shape rasterization | 0 | 0 |
| Core Graphics path fills | 14.3 | 5 |
| SwiftUI text rasterization | 85.4 | 2 |
| Glyph outline painting | 88.6 | 3 |
| Status bar and home indicator | 277.8 | 1 |
| PNG encoding | 962.1 | 2 |

A second baseline profile added a timer around named asset reads. At a
load of 58.8 it took 8.030 s overall. The catalog metadata and image
files took 53.8 ms across 26 reads for 13 assets, separate from decoding.
Its picture, callback order, and Canvas count matched the first run.

The fixture drives its backdrop with a timeline. The 150 draws invoke
the app's Canvas renderer, which logs each invocation. The fixture has
no separate animation driver draw. On this baseline the Canvas calls
alone took 5.313 s, compared with the 2.086 s bound for the whole first
picture excluding PNG. Reducing that work while keeping the recorded
callbacks requires reducing the cost of each draw or avoiding work in
the framework that surrounds the callback.

The startup changes read the system icon bundle's ASCII separators
directly as UTF-8, preserve the existing child map when reconciliation
has no children to remove, avoid copying decoded image bytes to check
whether they exist, and compute the source taps for high-quality image
reduction once per destination axis. The reduction retains the same
four samples, weights, and accumulation order.

In a separate optimized parser measurement, the best of five passes
through the same 3,892-entry icon bundle took 137.3 ms before and
27.2 ms after.

The optimized build passed both first-picture count tests and all 50
public `SwiftUI/AssetImages` probes. Three alternating full-build pairs
used the instrumented main libraries for the baseline and the item
libraries for the candidate. Every launch drew 150 Canvas frames before
replying, produced the same startup callback order and painting counts,
and wrote byte-for-byte identical PNGs.

| Pair | Load before | CPU before | CPU before less PNG | Load after | CPU after | CPU after less PNG |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 50.4 | 10.370 s | 9.502 s | 47.4 | 8.940 s | 8.162 s |
| 2 | 42.6 | 11.430 s | 10.480 s | 44.4 | 10.280 s | 9.383 s |
| 3 | 54.2 | 11.490 s | 10.546 s | 64.2 | 10.490 s | 9.545 s |

The paired minima excluding PNG show a 1.340 s gain. Their one-third
bound is 3.167 s. The earlier 2.086 s bound remains unmet as well.
The separate main profile measured 5.313 s of Canvas drawing inside
7.800 s of evaluation and layout before the reply. The branch reduces
reconciliation overhead per pass. It preserves the renderer invocations
and leaves the drawing work inside each moving Canvas frame to
`SwiftUI/FrameCostRest`.

The private title screen was also rebuilt against the full target and
launched in three alternating pairs with its own art. The instrumented
before runs used main's implementations. After runs used the item
libraries. The same executable served both sides of each pair.

| Pair | Load before | CPU before | PNG before | Load after | CPU after | PNG after |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 64.4 | 9.15 s | 1.192 s | 61.2 | 10.37 s | 1.220 s |
| 2 | 66.5 | 10.21 s | 1.083 s | 61.0 | 8.21 s | 1.067 s |
| 3 | 59.2 | 11.03 s | 1.158 s | 62.0 | 10.82 s | 1.220 s |

All three pairs produced identical startup logs and byte-for-byte
identical PNGs. The best before and after times were 9.15 s and 8.21 s.
The best run still exceeded 3 s. The private baseline timer around
named assets measured four reads at 0.157 to 0.227 ms total per launch.

### Remaining startup goal

Goal unmet: the own screen does not take at most a third of what it took on main, and the parts were not repaired in the order of their cost.

The moving fixture took 8.162 processor seconds excluding PNG against a 3.167-second bound. A probe could verify callback behavior for a future optimization, but meeting the measured bound requires implementation work that neither a probe nor the landing judges can supply.

## Copying a hierarchy capture into a bitmap

The AssetImages public probes `interpolation_lower_levels_tenfold` and
`interpolation_high_reductions` draw a hierarchy into a standard-range
`UIGraphicsImageRenderer` at scale 3, then use `CGContext.draw` under `.copy`
to read RGBA samples. The renderer's image has premultiplied BGRA bytes
([UIGraphicsImageRenderer](../UIKit/UIGraphicsImageRenderer.md), U13), and
the sample context has premultiplied RGBA bytes. The lower-level probe draws and
copies four times. The high-reduction probe draws and copies once.

The copy previously sampled and packed each pixel and composited it through
a coverage mask. A fully covered 1:1 copy at integral coordinates can write the
image rows directly, exchanging red and blue for BGRA input. This preserves
transparent pixels as well as opaque ones, including when the destination already
contains paint. The draw still uses the existing compositor for clips, global
alpha, shadows, nonidentity transforms, and sources that need decoding or
color conversion.
The behavior through and outside the drawn region follows the observations in
[ImageDrawing](../CoreGraphics/ImageDrawing.md), U30–U32.

`CapturedPixelsCostTests` captures a window with a single small image twice.
It checks that neither copy computes interpolation weights or converts sampled
components, and that the copied bytes match the existing compositor under a clip
that covers the whole image.

### Profile

The baseline was the full build at item start (`50e4ad21df`). The rendering
sources and the two probes matched main at `c28fe28594`. Function entry and
return times came from the probe host's main-thread processor clock. Values
are processor milliseconds followed by call counts. The one-minute load
averages were 302 and 237 for the old and new lower-level runs and 232 and
181 for the high-reduction runs, on 32 processors.

| Part | Lower levels before | Lower levels after | High reductions before | High reductions after |
|---|---:|---:|---:|---:|
| Open and lay out the window through the first hierarchy draw | 16.71, 1 | 22.81, 1 | 37.58, 1 | 36.19, 1 |
| `makeKeyAndVisible` within that setup | 1.17, 1 | 1.63, 1 | 1.46, 1 | 1.26, 1 |
| `drawHierarchy` | 191.75, 4 | 191.94, 4 | 299.13, 1 | 270.95, 1 |
| Make the reduced images | 2.76, 4 | 2.13, 4 | 32.62, 40 | 25.85, 40 |
| Draw the reduced pictures into the hierarchy | 8.13, 16 | 8.15, 16 | 45.20, 40 | 42.50, 40 |
| Copy the capture into the sample context | 8359.35, 4 | 31.28, 4 | 2106.48, 1 | 12.10, 1 |
| Read the samples, one call per sample location | 2.01, 24 | 1.64, 24 | 86.61, 1011 | 81.93, 1011 |
| Whole probe body | 8638.49, 1 | 312.98, 1 | 2717.05, 1 | 584.27, 1 |

The reduction and picture drawing are within the hierarchy time. Each of the
four 64-by-64 to 6-by-6 reductions ran once and its picture was used in each of
the four draws. The copy accounted for 97% of the lower-level baseline and
was the only part changed. The sample-reading figures include debugger
breakpoint overhead, which is most visible across the 1,011 high-reduction
sample locations.

With the debugger removed, the same public probe hosts ran three old and new
pairs, alternating the two full CoreGraphics libraries with the rest of the
build held fixed. Each result document was identical to the baseline, including
every recorded sample. The probe host's counted times and one-minute loads at launch
were as follows.

| Probe | Old load | Old counted seconds | New load | New counted seconds |
|---|---:|---:|---:|---:|
| Lower levels | 135.45 | 8.639 | 131.64 | 0.300 |
| High reductions | 131.64 | 2.571 | 195.27 | 0.453 |
| Lower levels | 207.58 | 8.667 | 316.89 | 0.305 |
| High reductions | 316.89 | 2.554 | 325.42 | 0.486 |
| Lower levels | 321.70 | 8.366 | 296.00 | 0.294 |
| High reductions | 296.00 | 2.570 | 305.14 | 0.481 |

The best counted time for the lower-level probe was 3.5% of its baseline.
For the high-reduction probe it was 17.7%.

Three further alternating lower-level pairs measured total process CPU
(user plus system), including host startup and result writing.

| Old load | Old CPU seconds | New load | New CPU seconds |
|---:|---:|---:|---:|
| 128.23 | 8.677 | 124.31 | 0.339 |
| 124.31 | 8.546 | 116.63 | 0.339 |
| 114.58 | 8.659 | 108.71 | 0.333 |

The best new time of 0.333 seconds was 3.9% of the best old time of 8.546
seconds, below the 25% bound. All six launches returned the baseline
result document.

## Recording moving canvases without a picture

The moving fixture can start an endless opacity animation beside the timeline.
A tap opens a second title and starts a new timeline and fade. The first-picture
tests hold 150 renderer runs with the timeline alone and 151 when the fade
starts, in distinct layout passes and with zero one-pixel bitmap trials.
The test for drawings that trap before a picture still checks the fill, clip,
image and width diagnostics.

A fill or clip can certify its transformed path coordinates using the bounds
of the path's control points. When that bound is inconclusive, checking
individual curve coordinates preserves the trial bitmap's diagnostics.
Computing the control bounds takes one traversal. Small gradients of
framework colors reuse their resolved stops within a renderer invocation.

The same fixture executable ran three alternating pairs against full builds.
The before build used the SwiftUI implementation at `bd3854dddb` and the
after build used the recording changes above. Other libraries were held
fixed. Launch is the app process's CPU time through the first tree reply.
Tap is its additional CPU time through the tap reply. Both precede any
picture read. Load is the one-minute average at launch on 32 processors.

| Pair | Load before | Launch before (s) | Tap before (s) | Load after | Launch after (s) | Tap after (s) |
|---|---|---|---|---|---|---|
| 1 | 72.0 | 8.26 | 6.41 | 77.0 | 4.58 | 3.41 |
| 2 | 192.4 | 8.63 | 7.23 | 190.0 | 4.18 | 3.54 |
| 3 | 263.1 | 8.57 | 7.26 | 261.4 | 4.31 | 3.32 |

The best launch was 50.6% of the baseline and the best tap was 51.8%.
The one-third launch bound is 2.75 CPU seconds. All six runs logged the
same app callbacks in order, with 151 renderer runs through the first reply
and another 150 through the tap reply. The first picture after the tap and
the picture after another 0.23 virtual seconds of movement each matched
their counterparts byte for byte across all six runs.

The first stroke trial comparison used two distinct strokes and a duplicate
draw of one of them in every invocation. Both builds ran the renderer 150
times, and trials fell from 450 to 2 with identical callbacks and PNG bytes.
The text and fixed-image fixtures gave the same counts and matched pictures
in their respective comparisons. Text layout itself uses the shared text
layout cache.

The trial caches now keep entries used by the previous and current renderer
invocations, shared with nested layers. The grid fixture draws 65 distinct
strokes, 33 distinct texts and a fixed image at 17 placements in every
renderer invocation. Each build drew 150 times in the comparison. Trials
fell from 17,250 to 115, all in the first invocation, with identical callback
logs and PNG bytes. The moving fixtures check the view passes independently
of the Canvas renderer count. The timeline alone takes 150 passes and 150
renderer calls. The timeline beside the fade takes 152 passes and 151
renderer calls. Fixed colors and gradient stops, samplers and perceptual
ramps use the same cache lifetime, with their appearance and interface
level checked before a renderer runs. Caller-supplied color providers and deferred images with
mutable drawing inputs still run at each call.

A frame that moves only a framework-owned solid background can update its
layer without another view pass. The moving solid-color fixture dropped
from 452 passes to 152 with the same 151 renderer calls, callback log,
and PNG bytes both after settling and during manual movement. Pending
layout, a detached layer, or another kind of moving value takes the full
pass. An animation frame that already needs a layout pass can consume a due
date from a built-in animation timeline during that pass. When the timeline
timer arrives first and the animation timer is already due at the same clock
reading, the timeline advances its date and leaves its layout request for
the animation tick. Holding the animation clock delivers any such request.
The scale fixture beside the 40 Hz timeline
gave 502 passes and 201 renderer runs in both builds, with matching
callbacks and pictures. Transform animations still take layout passes.
With a 120 Hz schedule beside the same scale animation, four timeline
updates join passes that the animation already needs. The full-build
comparison dropped from 602 to 598 passes, with 302 renderer runs and zero
bitmap trials. The callback logs, including every timeline date, and both
PNGs at the first reply and after another 0.23 virtual seconds agreed.
Transform-only pass removal belongs to `SwiftUI/UnseenTransforms`.
The custom animatable-data probe belongs to `SwiftUI/Animatable`.
The image variants that retain per-call trials are listed in the
[UnseenFrames gaps](../../known-gaps/SwiftUI/UnseenFrames.md).

### After the rebase

The full-build launch and tap comparison was repeated after rebasing onto
`f6c24bd718`, using its unchanged base SwiftUI sources for the before
library and the rebased libraries for everything else. These runs used
the timeline and fade fixture without the repeated-strokes option. Each
run gave 151 renderer calls through the first tree reply and 150 more
through the tap reply.

| Pair | Load before | Launch before (s) | Tap before (s) | Load after | Launch after (s) | Tap after (s) |
|---|---|---|---|---|---|---|
| 1 | 49.3 | 8.22 | 7.01 | 61.2 | 3.96 | 2.94 |
| 2 | 66.0 | 8.36 | 7.18 | 67.9 | 3.84 | 2.77 |
| 3 | 69.4 | 8.09 | 6.81 | 71.2 | 3.94 | 2.91 |

The best launch was 3.84 CPU seconds against 8.09 before (47.5%). The best
tap was 2.77 seconds against 6.81 before (40.7%).

### Review build

Three more alternating full-build pairs used the same launch and tap
fixture. The base SwiftUI library and the review library ran with the same
remaining frameworks. The app process was read after the tree reply and
after the tap reply, before any picture request. The one-minute load
average was sampled on 32 processors.

| Pair | Load before | Launch before (s) | Tap before (s) | Load after | Launch after (s) | Tap after (s) |
|---|---|---|---|---|---|---|
| 1 | 60.8 | 7.61 | 6.76 | 57.9 | 3.79 | 2.67 |
| 2 | 60.9 | 8.20 | 6.91 | 64.6 | 3.95 | 2.86 |
| 3 | 66.5 | 6.97 | 6.54 | 58.7 | 2.98 | 2.28 |

The best launch was 2.98 seconds against 6.97 before (42.8%). The best tap
was 2.28 against 6.54 (34.9%). The landing bound is 60% for each reply,
using the SwiftUI library from the main revision used for landing.
Every launch ran the renderer 151 times, and each tap ran it another
150 times.

### Landing comparison against `8f69576d39`

The same moving fixture executable ran three alternating pairs with the
full SwiftUI libraries from main and the item. The other frameworks stayed
fixed. The app process's user and system CPU time was read at the first tree
reply and again at the tap reply, before any picture request. Tap time is the
difference between those readings. Load is the one-minute average at launch
on 32 processors.

| Pair | Load before | Launch before (s) | Tap before (s) | Load after | Launch after (s) | Tap after (s) |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 66.2 | 6.95 | 6.11 | 65.0 | 3.51 | 2.43 |
| 2 | 65.5 | 7.37 | 6.31 | 67.3 | 3.26 | 2.30 |
| 3 | 66.1 | 6.61 | 5.61 | 61.1 | 3.23 | 2.29 |

The best launch was 3.23 seconds against 6.61 (48.9%). The best tap was
2.29 seconds against 5.61 (40.8%). Both were within the 60% bound. All six
runs logged the same callbacks through the tap, with 151 renderer calls
through the first reply and 150 more through the tap reply. The PNG after
the tap and the PNG after a further 0.23 virtual seconds each matched its
counterparts byte for byte.
