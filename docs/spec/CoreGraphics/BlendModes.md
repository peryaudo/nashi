<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes

Spec memo for compositing in a bitmap `CGContext`: the blend modes, the global alpha and
transparency layers. The compositing is implemented in `Sources/CoreGraphics` (`BlendCore.swift`,
`BitmapContext.swift`).
Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-22): oracle goldens exist for 412 public probes. The observations below cite the public golden names in `conformance/goldens/CoreGraphics/BlendModes/` unless another area is named.

The public golden `bounded_group_composite` records identical samples for a layer
bounded by a rectangle and a layer under an equivalent outer clip, with copy mode
and global alpha 0.5 (U13 and U18).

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

The entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/BlendModes"` cover
`CGBlendMode`, its conformances, all 28 cases (including `normal` and `copy`), `init(rawValue:)`
and `rawValue`. The entries originally in `CoreGraphics/BitmapContext` retain their compile probes
there. Every member that [B] lists has an entry.

The entries of `CGContext.beginTransparencyLayer(auxiliaryInfo:)`,
`beginTransparencyLayer(in:auxiliaryInfo:)` and `endTransparencyLayer()` are in
`CoreGraphics/CGContext` ([CGContext.md](CGContext.md)), and name the compile probes written here.
Their behavior is specified and probed in this area. The entries for `setBlendMode(_:)`,
`setAlpha(_:)`, filling, clipping and the graphics state are also in `CoreGraphics/CGContext`.
This area probes their effect on compositing.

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
input. `invalid_mode_negative`, `invalid_mode_next` and `invalid_mode_large`
each record successful construction and return from drawing, with center bytes
(72,143,112,204) and outside bytes (102,13,51,128). The sampled unknown modes
draw as normal.

**U2–U3.** The artistic modes use `Ra = Sa + Da - Sa Da`. A candidate for
the modes other than colorDodge and colorBurn is
`R = S (1 - Da) + D (1 - Sa) + Sa Da f(d,s)`, using the premultiplied
byte inputs. The numerical checks below quantify its agreement with the grids,
group alpha and ramps. A transparent backdrop gives the plain premultiplied source. For example,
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
| colorDodge | d/(1-s) followed by whole-composite clipping (see below) |
| colorBurn | 1-(1-d)/s followed by whole-composite clipping (see below) |
| softLight | d + (2s-1)d(1-d) |
| hardLight | 2 d s for s <= 0.5, otherwise 1 - 2(1-d)(1-s) |
| difference | abs(d-s) |
| exclusion | d+s-2 d s |

In particular `softLight_opaque` gives V (24,239,211,255) and W
(180,45,114,255), supporting the quadratic rule over the square-root and
piecewise-root candidates. `darken_opaque` gives V (13,179,179,255);
`lighten_opaque` gives (242,230,204,255), separating per-component extrema
from choosing a whole color.

For colorDodge and colorBurn the individual blend term can exceed its nominal
0...1 range at translucent inputs. The following candidates use the premultiplied
byte inputs expressed in 0...1. Write `B = S (1 - Da) + D (1 - Sa)`.
For nonzero source and destination alpha:

- colorDodge: `R = clamp(B + D Sa² / (Sa - S), 0, Ra)`.
  The added term is zero if D is zero; otherwise a zero denominator
  saturates the result to Ra.
- colorBurn: `R = clamp(B + Sa Da - (Da - D) Sa² / S, 0, Ra)`.
  When S is zero, a fully saturated destination component D = Da gives
  the term Sa Da; other destination components yield zero final color.

For zero source or destination alpha the artistic modes give the other
input on the sampled ramps. The colorDodge candidate reproduces V at
(Da,Sa) = (0.5,1) as (238,255,255,255) in `colorDodge_alpha_grid`
and `colorDodge_group`, and (143,204,204,204) at (0.5,0.6).
The group center is (75,166,166,166) for outer alpha 0.5 with translucent
content in `colorDodge_group_alpha`. Per-term clipping would instead
produce materially different colors. In `colorDodge_byte_ramp`, an
opaque backdrop (64,1,254,255) with source bytes (0,1,1,1) gives
(64,255,255,255). For the complementary alpha ramp with component
254/255 and destination alpha 254/255, `colorBurn_byte_ramp` has
destination (253,64,1,254), source (0,1,1,1) and result (0,64,1,254);
clipping the burn term separately would leave red near 252.
These whole-result candidates match the sampled grids and ramps as
quantified below.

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
(117,180,165), (200,137,162), (90,255,216).

The 60 samples per `m_luminance_bytes` golden also distinguish weights
(0.3,0.59,0.11) from (0.2126,0.7152,0.0722) and equal weights. For
opaque red over destination (127,128,129), hue gives (129,127,127),
saturation (40,148,255), color (255,73,73), luminosity (76,77,78).
For opaque blue over yellow, they give (224,224,255), (255,255,0),
(224,224,255), and (31,31,0), respectively. These constrain the
luminance-preserving gamut adjustment. Hue and saturation at translucent
near-neutral inputs expose a further quantization step: for hue with
opaque source (127,128,129) over half-alpha red, the result
(91,92,192,255) differs by up to 33 bytes from the unrounded
separable-alpha candidate. For saturation with half-alpha red over
opaque destination (127,128,129), the observed result (119,120,192,255)
differs by up to 35 bytes. Both are explained by quantizing the overlap
components first, so nearly equal components can become equal before
measuring the span.

A numerical candidate for the four nonseparable modes in these luminance
probes is to round `D Sa`, `S Da` and `Da Sa` to bytes, divide
the two overlap colors by the rounded overlap alpha, apply the
luminance and saturation adjustment above, then multiply by that overlap
alpha and add `B`. For opaque cases the overlap is the original
input. Using the recorded destination and source components rounded
at their input alpha, this candidate differs by at most 2, 2, 1 and 1
bytes for hue, saturation, color and luminosity respectively across
their 60 samples. With the simpler unrounded overlap calculation
the respective maxima are 51, 43, 1 and 1 bytes. The exact integer
arithmetic and tie rounding beyond these samples remain unspecified.

**Arithmetic used.** The nonseparable modes composite in bytes: the overlap
colors and alpha are rounded to the nearest byte, luminance weights are
(77,151,28)/256 and luminance is not rounded, saturation components are rounded
to nearest, the gamut adjustment's offset from the luminance is rounded up, the
overlap term is rounded down and the remaining term to nearest. With these steps
the public nonseparable goldens, `luminosity_alpha_grid` and
`hue_luminance_bytes` among them, match within the comparison tolerance; a few
samples still differ by 2 bytes, so the exact arithmetic remains unspecified.

### Byte-ramp comparisons

For every mode, `m_byte_ramp` records 240 triples of samples, with
component inputs 0, 1, 17, 63, 127, 128, 129, 191, 254 and 255 divided
by 255. Each component has eight complementary-alpha cases, eight
cases varying the source alpha over an opaque destination, and eight
varying destination alpha with opaque source. Alphas are
0, 1, 63, 127, 128, 191, 254 and 255 divided by 255.
The copy goldens supply the actual premultiplied source bytes and
the outside samples of the normal goldens supply the actual destination
bytes, including input quantization. For example `copy_byte_ramp`
at component 1/255 and source alpha 1/255 over the opaque backdrop
records (0,1,1,1) at center. Using those input bytes rather than the
unquantized RGB values, evaluating the equations above and rounding
the final channels to nearest byte gives the following maximum absolute
channel errors against the center samples of every corresponding golden
(including alpha). For this table the nonseparable modes use the
unrounded overlap formula, and dodge and burn use whole-result clipping.

| Modes | alpha_grid | group_alpha | byte_ramp |
|---|---:|---:|---:|
| normal, multiply, screen, overlay, darken, lighten, difference, exclusion | 0 | 0 | 0 |
| colorDodge, colorBurn | 0 | 0 | 1 |
| softLight, hardLight | 0 | 0 | 1 |
| hue, color | 1 | 1 | 1 |
| saturation | 1 | 1 | 2 |
| luminosity | 2 | 1 | 2 |
| clear, copy, sourceIn, sourceOut, sourceAtop, destinationOver, destinationIn, destinationOut, destinationAtop, xor | 0 | 0 | 0 |
| plusDarker, plusLighter | 0 | 0 | 0 |

The same comparison over the `m_opaque`, `m_limits` and `m_group` goldens gives at most 1 byte
for multiply (`multiply_group`), hardLight (`hardLight_limits`), hue, saturation and color,
at most 2 for luminosity (`luminosity_opaque`), and 0 for every other mode.

These comparisons support byte-quantized inputs and nearest-byte output
for the sampled compositing formulas. The residual errors leave the exact
arithmetic and tie rule unspecified. The separately clipped dodge and burn
terms fail the same comparison by as much as 253 and 252 bytes on the
ramps, respectively.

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
`normal_nan_alpha` leaves the translucent backdrop (102,13,51,128)
unchanged, and `copy_nan_alpha` gives (0,0,0,0) at center with the
same outside backdrop. NaN global alpha behaves as zero in these modes.

**Fractional coverage with destructive modes.**
`fractional_coverage_global_alpha` fills a rectangle spanning x = 0.5 to 2.5
over a translucent destination with clear, copy, sourceIn and destinationIn,
at global alpha 0.5 and 1. Its two half-covered edges have matching bytes.
The untouched destination is (102,13,51,128) in every sample. The edge
and interior bytes are:

| Mode | Global alpha | Edge | Interior |
|---|---:|---|---|
| clear | 0.5 and 1 | (51,7,26,64) | (0,0,0,0) |
| copy | 0.5 | (58,40,48,102) | (15,69,46,77) |
| copy | 1 | (66,75,71,140) | (31,138,92,153) |
| sourceIn | 0.5 | (55,24,38,83) | (8,35,23,39) |
| sourceIn | 1 | (59,42,49,102) | (16,69,46,77) |
| destinationIn | 0.5 | (66,8,33,83) | (31,4,15,39) |
| destinationIn | 1 | (82,10,41,102) | (61,8,31,77) |

Each edge channel is within one byte of the arithmetic mean of the
interior and untouched channel. For these four modes only, the samples
agree with interpolating by the coverage,
`R = (1 - coverage) D + coverage composite(S * globalAlpha, D)`.
In particular, clear leaves half the destination at the edge regardless
of global alpha. Exact intermediate byte rounding remains unspecified.

These four modes establish no rule for all modes. Consider two candidate rules
for a partly covered pixel (coverage c):

- **Interpolate:** `R = (1 - c) D + c composite(S g, D)`, g the global alpha.
- **Scale the source:** `R = composite(S g c, D)`, the source's premultiplied
  color and alpha multiplied by the coverage before the mode is applied.

For the four sampled modes the second rule is excluded: it would give zero for
clear at the edge and, for copy at global alpha 1, half the interior,
(15,69,46,77), where the golden records (51,7,26,64) and (66,75,71,140).

**Coverage at an edge for six further modes.**
`fractional_coverage_six_modes` uses the same fractional rectangle, with destination
(0.7, 0.5, 0.85) at alpha 0.75, opaque source (0.9, 0.3, 0.6) and global alpha
0.8. With the formulas of U2–U4 and nearest-byte output, the two rules predict
these edge bytes, at least one channel more than two bytes apart in every mode.
The interior and untouched samples check the operands and full composite.

| Mode | Interpolate (prediction) | Scale the source (prediction) |
|---|---|---|
| sourceOut | (90,55,97,121) | (23,8,15,26) |
| destinationAtop | (143,94,162,198) | (76,46,80,102) |
| plusLighter | (194,126,209,223) | (226,126,224,255) |
| plusDarker | (156,56,154,223) | (187,88,186,255) |
| colorDodge | (188,120,202,217) | (217,120,217,217) |
| colorBurn | (154,48,170,217) | (154,14,170,217) |

The public golden `fractional_coverage_six_modes.json` records these RGBA bytes.
Both half-covered edges agree for every mode, and the untouched backdrop is
(134,96,163,191) in every case. The arithmetic mean column is calculated from
the recorded interior and untouched backdrop.

| Mode | Recorded edge | Recorded interior | Arithmetic mean | Rule supported by edge |
|---|---|---|---|---|
| sourceOut | (90,56,97,122) | (46,15,31,51) | (90,55.5,97,121) | Interpolate |
| destinationAtop | (144,94,162,198) | (153,92,161,204) | (143.5,94,162,197.5) | Interpolate |
| plusLighter | (226,126,224,255) | (255,157,255,255) | (194.5,126.5,209,223) | Scale the source |
| plusDarker | (188,88,186,255) | (178,17,145,255) | (156,56.5,154,223) | Scale the source |
| colorDodge | (217,120,217,217) | (242,144,242,242) | (188,120,202.5,216.5) | Scale the source |
| colorBurn | (155,12,171,217) | (175,0,179,242) | (154.5,48,171,216.5) | Scale the source |

For sourceOut and destinationAtop, every edge channel is within one byte of
both the interpolation prediction and the recorded-sample mean. For plusLighter,
plusDarker, colorDodge and colorBurn, every edge channel is within two bytes of
the scaled-source prediction, while at least one channel differs from both the
interpolation prediction and the recorded-sample mean by more than two bytes.
The measured modes therefore support different coverage rules at these operands
and global alpha. The `colorBurn` edge fits a scaled source rounded to the
nearest byte before the mode is applied; the other exact intermediate rounding
remains unspecified. The six modes clear, copy, sourceIn, sourceOut,
destinationIn and destinationAtop interpolate. The formulas of the remaining
modes are linear in the source, so both rules give them the same result.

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

**U13.** Unlike ordinary fills, unbounded groups under clear, copy, sourceIn, sourceOut,
destinationIn and destinationAtop operate over the entire outer clip, including
unpainted pixels. Each mode's `m_group_reach` and `m_group_reach_alpha`
records a transparent unpainted pixel inside the clip and an unchanged
pixel outside it, for both an empty and a painted layer at outer alpha 1
and 0.5. The painted center is zero for clear and sourceOut; copy and
sourceIn keep the premultiplied source; destinationIn and destinationAtop
scale the opaque backdrop by the group alpha. Outer alpha 0.5 reduces the
painted alpha from 153 to 77 in the latter four modes.
For a rectangle-bound group under copy with outer alpha 0.5,
`bounded_group_composite` records the same samples as a group under an
equivalent outer clip. Unpainted pixels inside the rectangle are cleared,
while pixels outside retain the backdrop (see U18).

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
`bounded_group_composite` uses bounds x = 8 through 24 and a fill extending
from x = 0 to 16. Under copy with outer alpha 0.5, both the bounded layer
and the equivalent outer clip give RGBA bytes at x = 4, 12, 20 and 28
of (163,41,82,204), (16,69,46,77), (0,0,0,0) and (163,41,82,204),
respectively. The rectangle limits the group composite as a clip does
in this case, including clearing the unpainted region inside the bounds.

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
In `restore_inside_layer_further_restore` a further restore stays at
translation 1; the three bands after the additional fill are
(119,140,131,255), (63,156,198,255), (61,148,204,255).
In `save_inside_layer_further_restore` a further restore returns from
translation 3 to 1; the bands are (128,126,127,255), (198,93,77,255),
(97,169,137,255). The second sequence retains the pre-begin saved
state after the end; the first has already consumed it.

### Images, clipped groups and gray bitmaps

**Images.** `image_tiling_multiply`, `image_tiling_plusDarker` and
`image_tiling_sourceIn` draw a translucent image under each mode and sample a
column half covered by the rectangle or the clip. The untiled image composites
there at half coverage, by the fill's rule for the mode. The tiled image under a
half-pixel clip composites at a quarter: the edge is a quarter of the way from
the backdrop to the interior, as if the clip's coverage applied twice.

**Clipped groups.** `layer_partial_clip_multiply`, `layer_partial_clip_copy` and
`layer_partial_clip_colorDodge` agree with applying no further coverage to the
group at the clip's half-covered columns, the content already carrying it, while
copy keeps the uncovered half of the backdrop, also for an empty layer.

**Gray bitmaps.** `gray_multiply`, `gray_difference` and `gray_sourceIn` (no
alpha) and `gray_alpha_multiply`, `gray_alpha_difference` and
`gray_alpha_sourceIn` (premultiplied last) agree within one byte with the color
formulas applied to the gray component, a bitmap without alpha being opaque.
Without alpha, `gray_hue`, `gray_saturation`, `gray_color` and `gray_luminosity`
agree with the nonseparable formulas on three equal components: the first three
keep the destination's gray and luminosity takes the source's.

With premultiplied alpha the four modes record one result, not those formulas
(`gray_alpha_hue`, `gray_alpha_saturation`, `gray_alpha_color`,
`gray_alpha_luminosity`, and the `gray_alpha_range_` and `gray_alpha_faint_`
probe of each mode). Over a destination that is not transparent they agree within
one byte with `R = S (1 - Da) + D (1 - Sa)` and alpha
`min(1, 1 - Sa Da + 2/255)`; over a transparent one the source is stored.
`gray_alpha_other_grays_hue` shows the same with a second pair of grays. The
`2/255` is a fit to those samples, not a known arithmetic. A transparent source
leaves the destination, although the alpha of a source of alpha 13/255 is already
244/255 or more. At the half-covered column the source is scaled by the coverage
before this rule.

`image_tiling_normal` and `image_tiling_copy` record the quarter-coverage edge of
the tiled image under normal and copy too.

**Layers on gray.** `gray_layer_inside_` and `gray_layer_end_` probes show that a layer follows
its context: on a gray bitmap with an alpha byte, drawing inside the layer and
ending it use the gray rules above, and without alpha both use the color formulas.

**Skipped alpha.** `skip_byte_destination_` records every stored byte of gray and
RGB bitmaps with skipped alpha, over unpainted, cleared and caller-supplied
skipped bytes, by fills and layer ends. The colors composite over an opaque
pixel. The mode performed is the one an opaque destination reduces it to:
sourceIn is copy, sourceOut clear, sourceAtop normal, destinationAtop
destinationIn and xor destinationOut, and destinationOver leaves every byte.
With `K` the stored skipped byte and `Sa` the source alpha, the byte then
records, coverage applied as for the mode:

- `Sa + K (1 - Sa)` for normal, `Sa` for copy, 0 for clear, `K Sa` for
  destinationIn, `K (1 - Sa)` for destinationOut, `min(1, Sa + K)` for
  plusLighter;
- 1 for plusDarker and the separable modes, and for the nonseparable modes on RGB;
- the gray-alpha alpha above, with `Da = 1`, for the nonseparable modes on gray.

Ending a layer differs in two ways. On an RGB bitmap, normal (and so sourceAtop)
makes the byte 1. Where the group is transparent, the nonseparable modes leave
the byte, and so do the separable modes on gray.

**Images on gray.** The `gray_layer_image_` probes draw one-pixel images directly
and in a layer on gray bitmaps without alpha, with alpha and with skipped alpha.
An RGB image records the gray that the same color converts to
(`CGColor.converted(to:)`) and composites by the fill's rules, except under
destinationAtop, below.

**Gray byte arithmetic.** `gray_every_mode_`, `gray_edge_eighths_` and
`gray_layer_image_` agree within one byte with the following, on bytes, every
quotient truncated. A pixel's coverage `c` is the covered fraction times 255,
truncated (223, 191, ... 31 for left edges at 1/8 to 7/8).

- clear, copy, sourceIn, sourceOut, destinationIn and destinationAtop compose the
  whole source, then take `D (255 - c) / 255 + R c / 255`.
- The other modes first scale the source: `S c / 255`, rounded down on a bitmap
  with an alpha byte and up on one without.
- A separable mode records `(S (255 - Da) + D (255 - Sa) + B Sa Da) / 255`, `B`
  the blend of the unpremultiplied grays, and alpha `(255 Sa + 255 Da - Sa Da) / 255`.
  colorBurn's `B` is not limited below; the sum is.
- With an alpha byte, hardLight takes its darkening half for `2 S <= Sa + 1`,
  where a sum of 256 records 0.

**Wrapping fills on gray with alpha.** Fills of a premultiplied gray bitmap under
plusDarker, plusLighter, colorBurn and exclusion (`gray_alpha_full_range_`,
`gray_every_mode_alpha_`, `gray_edge_eighths_colorBurn`) use, for both source
bytes, the low byte of `S c` in place of the covered source: a wholly covered
source is negated modulo 256. Call these `n` and `m`. A zero `m` leaves the
pixel; over a transparent one `n, m` are stored. Otherwise plusLighter adds and
limits to 255; plusDarker records alpha `a = min(255, m + Da)` and gray
`(a - min(255, ((m - n) & 255) + Da - D)) & 255`; exclusion records
`n + D - 2 n D / 255` and colorBurn the separable formula, both with alpha
`m + Da - m Da / 255`, rounded to nearest. Layer ends under these modes, and
image draws, do not wrap. plusDarker, plusLighter and exclusion are observed at
full and half coverage, colorBurn at every eighth.

**destinationAtop images on gray with alpha.** `gray_image_destinationAtop_`
probes, direct and in a layer, record for gray and alpha alike
`R = -(D Sa + S (255 - Da)) & 255`, then `-(D (255 - c) + R c) & 255`. A tiled
draw composites by the ordinary formula (`gray_layer_image_compositing`).

**Alpha-only bitmaps.** `alpha_only_compositing`, `alpha_only_separable` and
`alpha_only_nonseparable` record the stored byte, within one byte of: for
sourceIn, sourceOut, sourceAtop, destinationOver, destinationIn, destinationOut,
destinationAtop and xor, the color formula with the destination byte as `D`,
`Da = 1`, and the source alpha as `S`; 0 for clear; and the alpha of the color
composite for the separable, nonseparable and plus modes.

The `alpha_only_coverage_` probes show the same coverage rules as color bitmaps
at a half-covered pixel. The `alpha_only_layer_inside_` probes show that drawing
inside a layer follows the alpha-only rule above on the layer's alpha. The
`alpha_only_layer_end_` probes record something else for ending a layer under a
mode: with `D` the destination byte, `X` the alpha-only rule applied to source
alpha `D` over `D`, and `a` the layer's alpha, the result is `D + (X - D) a`
within one byte. Pixels the layer left transparent keep `D` under every mode.

The `alpha_only_range_` and `alpha_only_layer_end_range_` probes repeat the
direct fills and layer ends over destination alphas 0 to 1, and both rules hold.
Under global alpha `g` a layer end uses source alpha `g D` in `X`, while `a`
stays the layer's own alpha; so clear and sourceOut do not change with `g`. For
plusDarker and plusLighter the sum is limited after the mix, `min(1, D + a g D)`:
destination byte 191 under a layer of alpha 153 gives 255, not 229. The
`alpha_only_layer_end_nested_` probes show that ending a layer into another
layer follows the same rule.

The `alpha_only_layer_end_clip_` probes show the layer-end rule at both columns
half covered by the clip, the layer's alpha carrying the coverage.

**Images in a layer on an alpha-only bitmap.** The `alpha_only_layer_image_`,
`alpha_only_layer_pixels_`, `alpha_only_layer_formats_`,
`alpha_only_layer_orders_`, `alpha_only_layer_words_` and
`alpha_only_layer_coverage_image_` probes record one-pixel images under each
mode. Let `A` be the image's alpha, 1 for an opaque image, except that a 16-bit
premultiplied-last RGB image takes `A` from its red component. Let `v` be:

- the red component for a premultiplied-last RGB image, 8 bits in the default
  byte order or 16 bits in either;
- the blue component, the first byte in memory, for a 32-bit little-endian
  premultiplied-first image;
- `A` otherwise: a gray image (opaque, premultiplied or straight-alpha last), a straight-alpha RGB
  image (alpha last or first), a premultiplied-first image in the default byte
  order, and an opaque RGB image (skipped alpha first or last, three bytes, and
  32-bit little-endian with skipped alpha first), and also a 32-bit
  little-endian premultiplied-last or straight-alpha image and a 16-bit
  straight-alpha (alpha last) or opaque image.

All agree within one byte with:

- Untiled: the alpha-only rule above with source alpha `v`, coverage included.
  But where no pixel of the draw is partly covered, sourceIn gives `A` and
  sourceAtop `A + D (1 - A)`. A half-pixel rectangle and a half-pixel clip both
  take `v` in those two modes, at whole pixels too.
- Tiled: a wholly covered pixel gets 0 for clear, sourceOut, destinationOut and
  xor; `D` for destinationOver, destinationIn and destinationAtop; `A` for
  sourceIn, sourceAtop and the separable and nonseparable modes; and
  `min(1, D + A)` for the plus modes. At the half-pixel clip's edge, covered a
  quarter as for other tiled draws, the plus modes give `min(1, D + A / 4)` and
  the others interpolate from `D` to that value.

A fully transparent 8-bit pixel follows both rules with `v = A = 0`
(`alpha_only_layer_transparent_`, premultiplied-last and straight-alpha last):
tiled, destinationOut, xor and sourceAtop give 0 where a single draw keeps `D`.

A 16-bit premultiplied-first image, in either byte order, follows neither rule
(`alpha_only_layer_words_`): a single draw leaves `D` under every mode, and a
tiled one gives what a transparent source gives under the alpha-only rule, 0
for clear, sourceIn, sourceOut, destinationIn and destinationAtop, and `D` for
the other modes.

## Awaiting goldens

These public probes have no golden yet.

- `gray_alpha_layer_fill_plusDarker`, `_plusLighter`, `_colorBurn` and `_exclusion` fill inside a
  layer ended under normal, on gray with alpha, over ranges of grays and alphas, at a whole and a
  half-covered pixel.
- `gray_alpha_edge_eighths_` of the same four modes fills directly with a left edge at 1/8 to 7/8
  of a pixel, over ranges of grays and alphas.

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

`fractional_coverage_global_alpha` deliberately samples the partially covered pixels
to measure the interaction of coverage and blending. Each mode's recorded array
contains one row of samples for global alpha 0.5 and one for global alpha 1.
Within each row the samples are the left edge, interior, right edge and untouched
destination, at memory row 4 and columns 0, 1, 2 and 4 respectively. The colors are
pair W with destination alpha 0.5 and source alpha 0.6. The recording uses the same
normalized premultiplied RGBA bytes as the other drawing probes.
`fractional_coverage_six_modes` records the same four pixels for each of its
six modes at global alpha 0.8, with the operands described above.

## Holdout coverage

The holdout repeats each mode with alternate color pairs and source/backdrop alphas,
including opaque and transparent backdrops. It repeats the group composite with
non-unit global alpha and both opaque and translucent layer content for every mode.
It repeats selected other group composites,
global-alpha comparisons, layer alpha and mode reset, nesting, bounded layers,
clipping, isolation and group reach with alternate drawing inputs. It also repeats, for one
mode each, the tiled image draw, the group under a partly covering clip and a gray-alpha fill.

## Not probed

Unspecified: confirm with a probe. Each point names the inputs that would settle it.

- **Other images in a layer on alpha-only bitmaps.** Indexed and straight-alpha-first gray images,
  little-endian gray images, 16-bit gray images, 16-bit straight-alpha-first and skipped-alpha-first
  RGB images, 16-bit RGB images without a 16-bit byte order, and images of other component depths
  end the process as unimplemented under modes other than normal and copy; the
  `alpha_only_layer_words_` drawing with each would settle them.
- **Gray wrapping and byte cases without a golden.** Fills under the four wrapping modes inside a
  layer, on a premultiplied-first gray bitmap, and (all but colorBurn) at coverages other than half;
  destinationAtop of an image of several pixels. Nashi wraps only direct fills of premultiplied-last
  bitmaps. The `gray_alpha_full_range_` drawing inside a layer and at eighth-pixel edges would
  settle them.
- **Scaled images under quality none.** Nashi draws enlargements on device axes, of whole factors on
  the pixel grid or of a one-pixel image; other mappings end the process as unimplemented.
  See [ImageDrawing](ImageDrawing.md#not-probed).
- **Other context formats.** Whether the modes blend the stored components of the context's own
  color space, or convert to RGB and back. Pair V, opaque and at (Da, Sa) = (0.5, 0.6), in a gray,
  a CMYK and a Display P3 context, for multiply, difference, hue and luminosity: the two answers
  give different stored components.
- **Floating-point contexts.** Whether results are limited to 0...1 and whether intermediates are
  still quantized to bytes. plusLighter and colorDodge with V at (1, 1) show the first; hue of
  (127,128,129)/255 over half-alpha red shows the second, since the rounded and unrounded overlap
  candidates above are tens of bytes apart there.
- **Exact byte arithmetic** of softLight, hardLight, colorDodge, colorBurn and the four
  nonseparable modes, where the formulas leave 1 or 2 bytes. An exhaustive sweep of the 256 by 256
  opaque component pairs per separable mode would separate the rounding rules; a grid of triples is
  needed for the nonseparable ones, as no single component determines their result. The present
  comparison tolerance of 2/255 does not require this.
- **A non-nil `auxiliaryInfo`.** Whether it changes anything: an empty dictionary and one with an
  arbitrary key, against `nil`, with the group of `outer_group_alpha`.
- **Shadows and layers.** Whether a shadow set before the layer falls from the group as one object
  and is off inside it, as [begin] says: two overlapping fills in a layer, against the same without
  one. This belongs to `CoreGraphics/Shadows`.
