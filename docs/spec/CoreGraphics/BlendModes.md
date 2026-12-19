<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes

Spec memo for compositing in a bitmap `CGContext`: the blend modes, the global alpha and
transparency layers (PROMPT.md §7.6 step 2, a baseline area: nothing under `Sources/`).
Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-18): oracle goldens exist for all 253 public probes. The observations below cite the public golden names in `conformance/goldens/CoreGraphics/BlendModes/` unless another area is named.

## Sources

Fetched 2026-12-18, one page at a time (for the reference pages, their DocC data). `B` stands for
`https://developer.apple.com/documentation/coregraphics/cgblendmode`, `C` for
`https://developer.apple.com/documentation/coregraphics/cgcontext`, `Q` for
`https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d`
(the archived Quartz 2D Programming Guide).

| Tag | Page |
|---|---|
| [B] | B, and the page of each case and of `init(rawValue:)`: B/multiply, B/colordodge, B/sourcein, B/init(rawvalue:) and so on, the member name in lower case |
| [begin] | C/begintransparencylayer(auxiliaryinfo:) |
| [beginIn] | C/begintransparencylayer(in:auxiliaryinfo:) |
| [end] | C/endtransparencylayer() |
| [alpha] | C/setalpha(_:) |
| [mode] | C/setblendmode(_:) |
| [Qpaths] | Q/dq_paths/dq_paths.html, "Setting Blend Modes" |
| [Qimages] | Q/dq_images/dq_images.html, "Using Blend Modes with Images" |
| [Qlayers] | Q/dq_trans_layers/dq_trans_layers.html |

[B] and [Qimages] refer to Adobe's PDF Reference, fourth edition (version 1.5), for the
mathematics of the modes. That book is not a source PROMPT.md §2.1.4 allows, and it was not read.

## Scope

The entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/BlendModes"`:

- the 26 cases of `CGBlendMode` other than `normal` and `copy`, its `init(rawValue:)` and `rawValue`;
- `CGContext.beginTransparencyLayer(auxiliaryInfo:)`, `beginTransparencyLayer(in:auxiliaryInfo:)`
  and `endTransparencyLayer()`.

The type `CGBlendMode`, its conformances, `normal`, `copy`, `setBlendMode(_:)`, `setAlpha(_:)`,
filling, clipping and the graphics state have their entries in `CoreGraphics/BitmapContext`. This
area probes their effect on compositing without listing them again. With the entries added here
every member that [B] lists has one, so the type entry no longer carries
`"membersTranscribed": false`.

- [B] lists `init(rawValue:)` with an `Int32` and no page for `rawValue`; that entry is the
  `RawRepresentable` requirement with the same type.
- `auxiliaryInfo` is a `CFDictionary?` without a documented default. [Qlayers] says that the
  dictionary has no use yet and that `NULL` is to be passed; the probes pass `nil`.
- Availability is what each page states. [B] and its cases give no version. No page gives one for tvOS.
- Elsewhere: shadows (`CoreGraphics/Shadows`), images (`CoreGraphics/ImageDrawing`), edges
  (`CoreGraphics/EdgeCoverage`).

## Documented behavior

### Terms

[B] writes R for the premultiplied result, S and D for source and destination color, both with
alpha included, and Ra, Sa, Da for the alphas. Below, lower-case `s` and `d` are components that are
**not** multiplied by alpha (`S = s * Sa`, `D = d * Da`).

The mode is part of the graphics state, `normal` by default [Qpaths]. [Qpaths] says that a restore
brings back `normal`; read with the rest of the guide, it brings back the saved mode, which the
golden `BitmapContext/nested_state` agrees with.

### Modes with a formula [B]

| Mode | R |
|---|---|
| `clear` | 0 |
| `copy` | S |
| `sourceIn` | S Da |
| `sourceOut` | S (1 - Da) |
| `sourceAtop` | S Da + D (1 - Sa) |
| `destinationOver` | S (1 - Da) + D |
| `destinationIn` | D Sa |
| `destinationOut` | D (1 - Sa) |
| `destinationAtop` | S (1 - Da) + D Sa |
| `xor` | S (1 - Da) + D (1 - Sa); not a bitwise operation on the pixels |
| `plusDarker` | max(0, 1 - ((1 - D) + (1 - S))) |
| `plusLighter` | min(1, S + D) |

The pages do not say that the alpha channel follows the same formula (U3).

`normal` has no formula on [B]; [Qpaths] gives alpha * foreground + (1 - alpha) * background. The
goldens `BitmapContext/normal_blend` and `BitmapContext/copy_blend` agree with
`R = S + D (1 - Sa)` and `R = S`, over the backdrops they sample.

### Modes described in words [B] [Qpaths] [Qimages]

| Mode | What the pages say |
|---|---|
| `multiply` | product of source and background; never lighter than either |
| `screen` | product of the inverses (inverted again, by the next statement); never darker than either |
| `overlay` | multiplies or screens, depending on the **background**; keeps its highlights and shadows |
| `darken` | the darker of the two samples |
| `lighten` | the lighter of the two samples |
| `colorDodge` | brightens the background by the source; a black source changes nothing |
| `colorBurn` | darkens the background by the source; a white source changes nothing |
| `softLight` | source above 50% gray lightens like a dodge, below darkens like a burn, equal leaves the background; a pure black or white sample does not give pure black or white |
| `hardLight` | source above 50% gray screens, below multiplies; a pure black or white sample gives pure black or white |
| `difference` | the darker sample subtracted from the lighter; a black source changes nothing, white inverts the background |
| `exclusion` | like `difference` with less contrast; the same statements for black and white |
| `hue` | hue of the source; saturation and luminance of the background |
| `saturation` | saturation of the source; hue and luminance of the background; a pure gray background does not change |
| `color` | hue and saturation of the source; luminance of the background |
| `luminosity` | luminance of the source; hue and saturation of the background; the inverse of `color` |

- For `hardLight` with a source of exactly 50% gray the pages say that the *source* does not change,
  where for `softLight` it is the background (U5).
- The pages give no equation for these modes, and do not say whether "sample" means one component or
  the whole color (U4), nor how alpha takes part (U2).

### Global alpha [alpha]

`setAlpha(_:)` sets the opacity of what is drawn, limited to 0...1. `BitmapContext/alpha_product`,
`alpha_replacement` and `alpha_clamp` show that it multiplies the color's alpha, replaces the
earlier global alpha and is clamped, all under `normal`.

### Transparency layers [begin] [beginIn] [end] [Qlayers]

- From begin to end, drawing goes to a separate destination that starts fully transparent. At the
  end the result is composited into the context as one object, under the context's global alpha,
  shadow and clip.
- Beginning a layer sets the global alpha to 1 and turns the shadow off; ending it brings the
  earlier values back. [Qlayers] adds that the blend mode becomes `normal`, with other unnamed
  parameters of the final composite. [begin] says instead that every parameter but the alpha and the
  shadow is unchanged. The two disagree on the blend mode (U7).
- Each context has a stack of layers, and layers nest.
- The form with a rectangle (user space) differs only in that the content is bounded by it.
- [begin] advises a small clip before the call, for speed.

## Oracle answers

The following describe the observed samples. Equations inferred from finite samples describe
numerical agreement at the sample tolerance; exact intermediate precision remains unspecified.
For a mode name `m`, references such as `m_alpha_grid` mean the individual golden with that
mode's name as its prefix. The opaque and alpha-grid probes use two RGB pairs V and W:

- V: destination (0.05, 0.9, 0.7), source (0.95, 0.7, 0.8).
- W: destination (0.8, 0.1, 0.4), source (0.2, 0.9, 0.6).
- The grid uses (Da, Sa) = (1, 0.6), (0.5, 1), (0.5, 0.6), (0, 1), (0, 0.6).
  The opaque probe adds (1, 1).

### Modes

**U1.** The complete named raw-value domain, in order from 0 through 27, is

| Raw | Case | Raw | Case |
|---|---|---|---|
| 0 | normal | 14 | color |
| 1 | multiply | 15 | luminosity |
| 2 | screen | 16 | clear |
| 3 | overlay | 17 | copy |
| 4 | darken | 18 | sourceIn |
| 5 | lighten | 19 | sourceOut |
| 6 | colorDodge | 20 | sourceAtop |
| 7 | colorBurn | 21 | destinationOver |
| 8 | softLight | 22 | destinationIn |
| 9 | hardLight | 23 | destinationOut |
| 10 | difference | 24 | destinationAtop |
| 11 | exclusion | 25 | xor |
| 12 | hue | 26 | plusDarker |
| 13 | saturation | 27 | plusLighter |

`raw_values`, `raw_domain` and `raw_round_trip` record the values and successful round trips.
`raw_invalid` records successful initialization with raw values -1, 28 and 1000, preserving each
input. Drawing with these values has no observation yet.

**U2–U3.** Across both pairs and all five alpha combinations, the 15 artistic modes agree with
`R = S (1 - Da) + D (1 - Sa) + Sa Da f(d,s)` and `Ra = Sa + Da - Sa Da`.
A transparent backdrop gives the plain premultiplied source. For example,
`multiply_alpha_grid` records center bytes (78,148,139,204) for V at (0.5,0.6)
and (145,107,122,153) at (0,0.6). The alpha of normal and the compositing modes
agrees with applying their documented color formula to the alpha channels, as shown by
`normal_alpha_grid`, `clear_alpha_grid`, `copy_alpha_grid`, and each of
`sourceIn_alpha_grid` through `xor_alpha_grid` in raw-value order.
Both plus modes agree with `Ra = min(1, Sa + Da)`. For plusLighter, the color agrees
with `min(1,S+D)`; for plusDarker it agrees with
`max(0, Ra - (Da - D) - (Sa - S))`. The latter differs from the literal
premultiplied formula in [B] for translucent inputs.
For V at (0.5,0.6), `plusLighter_alpha_grid` records (151,222,211,255)
and `plusDarker_alpha_grid` records (125,196,185,255); with a fully transparent
backdrop both give the source.

**U4.** The opaque and limits goldens support the following component functions
for the separable artistic modes (the corresponding `m_opaque`, `m_limits`).
For overlay, exchange source and destination in hardLight.

| Mode | Function supported by samples |
|---|---|
| multiply | d s |
| screen | d + s - d s |
| overlay | 2 d s for d <= 0.5, otherwise 1 - 2(1-d)(1-s) |
| darken | min(d,s), by component |
| lighten | max(d,s), by component |
| colorDodge | min(1,d/(1-s)), with black destination giving 0 |
| colorBurn | max(0,1-(1-d)/s), with white destination giving 1 |
| softLight | d + (2s-1)d(1-d) |
| hardLight | 2 d s for s <= 0.5, otherwise 1 - 2(1-d)(1-s) |
| difference | abs(d-s) |
| exclusion | d+s-2 d s |

In particular `softLight_opaque` gives V (24,239,211,255) and W
(180,45,114,255), supporting the quadratic rule over the square-root and
piecewise-root candidates. `darken_opaque` gives V (13,179,179,255);
`lighten_opaque` gives (242,230,204,255), separating per-component extrema
from choosing a whole color.

The nonseparable outputs support luminance weights (0.3, 0.59, 0.11)
and saturation measured as max minus min. A candidate consistent with
`hue_opaque`, `saturation_opaque`, `color_opaque`, `luminosity_opaque`
and their limits samples sets saturation by scaling the component span
from zero to the requested span (zero span becomes gray), then sets
luminance by adding the same offset to each component. If any component
falls below zero or above one, scale the differences from the target
luminance until the extreme reaches the corresponding bound, preserving
luminance. Hue takes the source with destination saturation and luminance;
saturation takes the destination with source saturation and destination
luminance; color sets source luminance to destination luminance; luminosity
sets destination luminance to source luminance. Here setting luminance means
adjusting the supplied color's luminance to the specified value.
For V, the four goldens in that order give RGB bytes (255,108,166),
(117,180,165), (200,137,162), (90,255,216). Exact weights and rounding
beyond the sampled colors remain unspecified.

**U5–U6.** The limits probes include black, mid-gray, white, saturated
and mixed colors. `colorDodge_limits` gives black for black destination
and white source; `colorBurn_limits` gives white for white destination
and black source. `softLight_limits` preserves black and white destinations;
a gray source of 0.5 preserves the sampled destination. `hardLight_limits`
also preserves the sampled destination within one byte at source gray 0.5,
resolving the ambiguous wording in [B]. The mathematical branch at exactly
0.5 is indistinguishable at the byte precision here.
For gray source 0.5 over W's destination, `hue_limits`,
`saturation_limits` and `color_limits` give RGB (88,88,88);
`luminosity_limits` gives (244,66,142). For gray destination 0.5
and W's source, hue and saturation leave (128,128,128), color gives
(11,190,113), luminosity gives (168,168,168). With both gray (0.5
destination, 0.2 source), hue, saturation and color give (128,128,128),
luminosity gives (51,51,51).

### Reach and global alpha of a fill

**U10.** A rectangular fill affects only its shape in all sampled modes,
including clear, copy, sourceIn, sourceOut, destinationIn and destinationAtop.
The two outside samples retain the background in each mode's opaque and
alpha-grid goldens.

**U11.** Every `m_global_alpha` golden has identical samples for global alpha
0.6 with opaque color and color alpha 0.6 with global alpha 1. For copy, the
center is (145,107,122,153) in both cases and clear gives zero in both cases.
This supports multiplying source alpha before composition.

**U12.** In the noneSkipLast format, the center's stored RGBA-sized bytes are
as follows, even though the fourth byte has no declared alpha semantics.
The outside samples are (13,230,179,255) in all five probes.

| Golden | Center bytes |
|---|---|
| clear_no_alpha | 0,0,0,0 |
| copy_no_alpha | 145,107,122,153 |
| sourceOut_no_alpha | 0,0,0,0 |
| destinationOver_no_alpha | 13,230,179,255 |
| xor_no_alpha | 5,92,72,102 |

### Transparency layers

**U7.** `inner_mode_reset` records the later opaque fill's color in the overlap
inside a layer begun under multiply. The inside mode resets to normal, agreeing
with [Qlayers] and contradicting [begin]'s statement that only alpha and shadow
change.

**U8–U9.** `group_end_inner_mode` begins with multiply, paints under normal, then
sets screen before ending. Center bytes (127,170,173,255) and (78,147,139,204)
for opaque and translucent groups match multiply. The group uses the outer mode.
Each `m_group` tests this composition with group opacity 1 and 0.6 over V at
backdrop alpha 0.5, and `m_group_alpha` repeats with outer alpha 0.5.
The center samples agree with applying the outer blend to the group after
scaling its premultiplied color and alpha by the outer alpha. For instance
copy gives (121,90,102,128) and (73,54,61,77) with outer alpha 0.5;
clear gives zero. `outer_group_alpha` gives alpha 128 in all three samples
of overlapping opaque fills at outer alpha 0.5, with the upper color in the
overlap. `inner_and_outer_alpha` gives center alpha 31 for color alpha 0.6,
inner alpha 0.4 and outer alpha 0.5, agreeing with their product.

**U13.** Unlike ordinary fills, groups under clear, copy, sourceIn, sourceOut,
destinationIn and destinationAtop operate over the entire outer clip, including
unpainted pixels. Each mode's `m_group_reach` and `m_group_reach_alpha`
records a transparent unpainted pixel inside the clip and an unchanged
pixel outside it, for both an empty and a painted layer at outer alpha 1
and 0.5. The painted center is zero for clear and sourceOut; copy and
sourceIn keep the premultiplied source; destinationIn and destinationAtop
scale the opaque backdrop by the group alpha. Outer alpha 0.5 reduces the
painted alpha from 153 to 77 in the latter four modes.

**U14.** `isolated_multiply` and `isolated_destinationOver` give the same center
as a normal translucent fill over the outer backdrop, consistent with an
initially transparent isolated layer. `isolated_clear` removes only the
center of the layer's earlier fill, exposing the original backdrop there;
`isolated_clear_rect` removes all of the layer's sampled drawing.

**U15.** `data_during_layer` records nonnil data during the layer, with all samples
unchanged from before begin. The composite appears after end.

**U16.** With balanced state calls, `restored_fill`, `restored_alpha`,
`restored_mode`, `restored_transform` and `restored_clip` record the pre-begin
fill, global alpha (0.5, giving a stored alpha of 77 with color alpha 0.6),
mode (multiply), CTM translation (2,3) and clip (0,0,16,24)
after the end. This is more restoration than the alpha and shadow named
in [begin]. `path_across_layer` records a nonempty path both inside and
after the layer, and fills both the rectangle added before begin and the
rectangle added inside it.

**U17.** `clip_before_layer`, `clip_inside_layer` and `clip_without_layer`
give identical samples, only the center band painted.

**U18.** `layer_rect_bounded`, `layer_rect_translated` and `layer_rect_negative`
paint only the center band, supporting user-space transformation at begin
and standardization of negative size. `layer_rect_infinite` paints every
sample; `layer_rect_null`, `layer_rect_outside` and `layer_rect_zero_width`
leave all samples transparent. `layer_clip_box_bounded` gives (8,0,8,24)
and `layer_clip_box_unbounded` gives (0,0,24,24).

**U19.** `nested_alpha` gives center alpha 39 for the sampled nested group
(color alpha 0.6 and both outer alphas 0.5). `nested_multiply` gives center
(119,106,41,255) versus (225,87,40,255) outside, consistent with compositing
the inner group against the outer group's content before compositing that
group onto the bitmap.

**U20.** All four unbalanced-call probes return. `end_without_begin`
allows subsequent drawing (center [113,148,133,255]); `begin_without_end`
leaves data at the pre-begin color. The state stack observations suggest
begin pushes a graphics state and end pops one. In `restore_inside_layer`,
the inner restore returns to translation 3 and end returns to translation 1;
the three bands give (119,140,131,255), (214,67,71,255), (61,148,204,255).
In `save_inside_layer`, end restores translation 3 despite begin at 1;
the bands give (128,126,127,255), (167,58,128,255), (97,169,137,255).
Further draws/restores after these sequences would be needed to determine
the remaining stack contents.

## How the probes record

As in `CoreGraphics/BitmapContext`: RGBA, 8 bits, device RGB, `premultipliedLast` unless the probe is
about the format; stored premultiplied bytes divided by 255, recorded as `.sample`; sample centers
at least 1.5 points from every edge, the edges of the overlap, of the clip and of the layer's
rectangle included. The background is painted with `normal` on a new, transparent bitmap. Each
drawing probe also samples a background pixel the source does not cover. The byte-ramp probes
record stored components divided by 255 as `.sample`, with the same 2/255 comparison tolerance
as other drawing probes. The six-decimal golden values retain enough precision to recover each
original byte for analysis of rounding. The nonseparable-mode probes use the same recording
method for near-neutral and saturated color pairs.

## Holdout coverage

The holdout repeats each mode with alternate color pairs and source/backdrop alphas,
including opaque and transparent backdrops. It repeats selected group composites,
global-alpha comparisons, layer alpha and mode reset, nesting, bounded layers,
clipping, isolation and group reach with alternate drawing inputs.

## Follow-up probes awaiting oracle answers

- For each of the constructible raw values -1, 28 and 1000 observed in
  `raw_invalid`, draw over a translucent backdrop in a separate probe and record
  return and pixels. These cases may terminate the process.
- For `setAlpha(.nan)`, make an opaque source fill over a translucent backdrop,
  in separate probes under `normal` and `copy`.
- Continue each U20 unmatched save or restore sequence with a further restore,
  recording its CTM and the pixels before and after a fill with the remaining state.
- For every mode, record exact bytes for a bounded component ramp spanning 0, 1,
  17, 63, 127, 128, 129, 191, 254 and 255 (as fractions of 255). Vary both
  alphas on complementary ramps, and vary each independently with the other
  held opaque. For the four nonseparable modes, also vary near-neutral colors
  by individual channel and use saturated pairs with differing luminance that
  require gamut adjustment under candidate formulas, at opaque and translucent
  alphas. These observations refine rounding, luminance weights and bound adjustment.

## Not probed

The following remain unspecified by these finite samples:
- The modes in gray, CMYK, floating-point and wide-gamut contexts: pair V in a context of each kind.
- A non-nil `auxiliaryInfo`: an empty dictionary and one with an arbitrary key, against `nil`.
- A shadow set before or inside a layer: for `CoreGraphics/Shadows`.
