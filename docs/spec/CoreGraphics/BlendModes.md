<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/BlendModes

Spec memo for compositing in a bitmap `CGContext`: the blend modes, the global alpha and
transparency layers (PROMPT.md §7.6 step 2, a baseline area: nothing under `Sources/`).
Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-18): documentation only. No probe of this area has run on the oracle.
The only oracle answers below are goldens of `CoreGraphics/BitmapContext`, cited by name.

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

## Unspecified: confirm with a probe

The candidates named here are hypotheses made to choose inputs that separate them. None is a
statement about Apple's code; the goldens decide.

**Modes**

- U1. The raw value of each case, and what `CGBlendMode(rawValue:)` gives for -1, 28 and 1000: `nil`
  or a value, and then which `rawValue`. No rule gives the raw values, so all 28 must be recorded
  (R68). `BitmapContext/enum_values` has `normal` 0 and `copy` 17.
- U2. How alpha enters the 15 modes described in words. Candidate (a):
  `R = S (1 - Da) + D (1 - Sa) + Sa Da f(d, s)` with `Ra = Sa + Da - Sa Da`. Candidate (b): the
  function taken over the premultiplied D, the result mixed by Sa alone. For `screen` and
  `exclusion` the two give the same color, so those modes cannot decide it. Also: over a
  fully transparent backdrop, whether each of them leaves the plain source (a) or something else.
- U3. Alpha and color of `plusLighter` and `plusDarker`. For `plusLighter`: `Ra = min(1, Sa + Da)`
  or another rule. For `plusDarker`, read literally over premultiplied values, two translucent
  layers lose alpha (`Sa + Da - 1`); the alternative keeps `Ra = min(1, Sa + Da)` and
  `R = max(0, Ra - (Da - D) - (Sa - S))`. Over an opaque backdrop with an opaque source the two
  agree, so a translucent one is needed. The same samples settle whether the other modes with a
  formula apply it to the alpha channel.
- U4. The function `f` of each mode over opaque colors:
  - `darken` and `lighten`: per component, or the whole color of lower or higher luminance;
  - `softLight`: for a source above 0.5, a square root of `d` throughout, a polynomial for `d` up to
    0.25, or a form without a root;
  - `colorDodge` and `colorBurn`: a quotient (`d / (1 - s)`, `1 - (1 - d) / s`) limited to 0...1, or another;
  - `hue`, `saturation`, `color`, `luminosity`: the weights of the luminance (0.3, 0.59, 0.11; or
    0.2126, 0.7152, 0.0722; or equal), and how a color outside 0...1 is brought back;
  - `exclusion`: `d + s - 2 d s` or another.
- U5. The limits of `f`: source components 0, 0.5 and 1 over background components 0, a middle value
  and 1. Open are above all `colorDodge` with source 1 over background 0 and `colorBurn` with
  source 0 over background 1 (both quotients are 0/0), `softLight` at 0 and 1, `hardLight` at 0.5.
- U6. `hue`, `saturation`, `color` and `luminosity` when the source, the background or both are gray:
  a gray source has no hue to give, and a gray background has none to keep.

**Reach and alpha of a fill**

- U10. Whether a mode whose result is not D where the source is absent (`clear`, `copy`, `sourceIn`,
  `sourceOut`, `destinationIn`, `destinationAtop`) changes pixels inside the clip but outside the filled
  shape. By the formulas with S = 0 it would clear them.
- U11. Whether a global alpha of 0.6 with an opaque color gives the same pixels as a color alpha of
  0.6, in every mode. The alternative for `copy`, `clear` and the `In`, `Out` and `Atop` modes is a
  mix of the mode's full result with D.
- U12. The modes in a context without alpha (`noneSkipLast`), where Da should be 1: the colors and the
  fourth byte after `clear`, `sourceOut`, `destinationOver`, `xor` and a translucent `copy`.

**Transparency layers**

- U7. The blend mode inside a layer begun under `multiply`: `normal` or `multiply`. Two overlapping
  opaque fills inside the layer tell; a single fill does not, since over a transparent
  backdrop both may give the source.
- U8. The blend mode at the end: whether the group goes into the context under the mode set before
  begin, under `normal`, or under a mode set inside the layer. Record it for every mode: with
  one opaque group and with a translucent one, at outer alphas 1 and 0.5. The pages do not name
  the blend mode there at all.
- U9. Global alpha and group: two overlapping opaque fills under an outer alpha of 0.5. One object
  gives a uniform stored alpha and only the upper color in the overlap. Also: color alpha,
  an alpha set inside the layer and the outer alpha together (product or replacement). For every
  mode, distinguish whether the outer alpha scales the premultiplied group before blending or
  interpolates the full blend result with the backdrop. The alternatives differ for the modes
  listed in U13, among others.
- U13. The reach of the group at its end under `copy`, `clear`, `sourceIn`, `sourceOut`,
  `destinationIn` and `destinationAtop`: pixels the group did not paint, inside and outside the clip;
  and the same for a layer that holds no drawing. Repeat at an outer alpha of 0.5 to distinguish
  whether the unpainted part of the group is composited with scaled source alpha or the mode
  result is interpolated with the original backdrop.
- U14. Whether the layer is isolated: a `multiply` or `destinationOver` fill inside it acts on the
  layer's own content only, not on what the context held before. `clear(_:)` and a `.clear` fill inside
  it: whether they remove layer content only.
- U15. What `data` shows between begin and end: the pixels as before begin, or the layer's drawing.
- U16. Which state set inside the layer survives the end: fill color, CTM, clip, global alpha, blend
  mode, current path. [begin] names only alpha and shadow as restored; the alternative is a full
  restore as by `restoreGState()`. Also whether a current path begun before the layer is still there inside it.
- U17. The clip: one set before begin limits the result; one set inside limits the later
  drawing in the layer. Whether the pixels differ from clipping the same drawing without a layer.
- U18. The rectangle of `beginTransparencyLayer(in:auxiliaryInfo:)`: whether drawing outside it is cut
  off; whether it passes through the CTM at begin; and what the rectangles of zero width, `.null`,
  `.infinite`, with a negative size and wholly outside the bitmap do. `boundingBoxOfClipPath`
  inside the layer, with and without a rectangle.
- U19. Nesting: an inner group at alpha 0.5 in an outer group at alpha 0.5, and an inner group under
  `multiply`, which would see the outer group's content and not the context's.
- U20. Unbalanced calls: `endTransparencyLayer()` without a begin; a layer begun and never ended,
  with `data` read afterwards; `saveGState()` before begin and `restoreGState()` inside, then the end;
  `saveGState()` inside and the end without a restore. Whether each returns, and what later drawing
  and state show. For the save and restore cases, assign distinct fill colors, alphas and CTMs
  at each state level, paint separate bands before and after the unmatched state call, and
  record the resulting pixels and the CTM after ending the layer. Each belongs in a probe of
  its own, since the process may end.

## Inputs that separate the candidates

Computed for the candidate functions of U4 (not observed). Distances are the largest difference of
one component, in units of 1/255; the `.sample` tolerance is 2.

- **Pair V:** background (0.05, 0.9, 0.7), source (0.95, 0.7, 0.8). Over opaque colors every two of the
  candidate functions, the three soft lights and the three sets of luminance weights included, lie
  at least 11 apart. With a source alpha of 0.6 they lie at least 7 apart, with a background
  alpha of 0.5 at least 5, with both at least 3.
- **Pair W:** background (0.8, 0.1, 0.4), source (0.2, 0.9, 0.6). V has no source component below
  0.5; W has one, as `hardLight` and `softLight` need. W alone does not separate `hue` from
  `color`, nor the weights under `saturation`, so it only adds to V.
- For the alpha rules: background alpha 1, 0.5 and 0 against source alpha 1 and 0.6, for each mode.
  Candidates (a) and (b) of U2 lie at least 15 apart in the modes that can decide it, over V and W
  with a background alpha of 0.5.
- For U5 and U6: bands of black, middle gray, white and a saturated color, as background and as
  source. A gray of 0.5 is stored as 128/255 (`BitmapContext/gray_fill`), so the branch at
  0.5 may be taken on either side; a function that is continuous there hides this.

## How the probes record

As in `CoreGraphics/BitmapContext`: RGBA, 8 bits, device RGB, `premultipliedLast` unless the probe is
about the format; stored premultiplied bytes divided by 255, recorded as `.sample`; sample centers
at least 1.5 points from every edge, the edges of the overlap, of the clip and of the layer's
rectangle included. The background is painted with `normal` on a new, transparent bitmap. Each
drawing probe also samples a background pixel the source does not cover.

## Holdout coverage

The holdout repeats each mode with alternate color pairs and source/backdrop alphas,
including opaque and transparent backdrops. It repeats selected group composites,
global-alpha comparisons, layer alpha and mode reset, nesting, bounded layers,
clipping, isolation and group reach with alternate drawing inputs.

## Not probed

Nothing has run yet. Outside the plan, each "Unspecified: confirm with a probe":

- The rounding of each mode to bytes: exact bytes over a range of components and alphas would settle it.
- `setAlpha(.nan)`: one opaque fill after it, under `normal` and under `copy`.
- Drawing with a `CGBlendMode` made from a raw value that names no case: the result of one fill, if U1 finds
  that such a value can be made.
- The modes in gray, CMYK, floating-point and wide-gamut contexts: pair V in a context of each kind.
- A non-nil `auxiliaryInfo`: an empty dictionary and one with an arbitrary key, against `nil`.
- A shadow set before or inside a layer: for `CoreGraphics/Shadows`.
