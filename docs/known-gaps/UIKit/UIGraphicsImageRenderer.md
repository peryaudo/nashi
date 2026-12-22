<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIGraphicsImageRenderer

- 2026-12-18 (spec) `UIGraphicsImageRendererFormat.init(forTraitCollection:)`
  (https://developer.apple.com/documentation/uikit/uigraphicsimagerendererformat/init(fortraitcollection:))
  has a page with a declaration and no text. It is a second spelling of `init(for:)`, which has a
  full page. It has no `api-docs` entry; a target app that calls it is the reason to add one.

## Public probes left failing on the target (2026-12-21)

Probe IDs are relative to `UIKit/UIGraphicsImageRenderer/`.

Strokes. `UIGraphicsRendererContext.stroke(_:)` and `stroke(_:blendMode:)` are
`nashiUnimplemented`, and `CGContext` declares no `stroke`, `setLineJoin` or `setLineDash`.
The oracle records the strokes' samples (memo U23–U26 and U50); the target gives none.
All of these probes, and `stack_stroke_colors`, wait for the backlog line
`CoreGraphics/StrokeOnTarget`. The renderer context's two stroke methods draw with it and are
written when it has landed.

- Trap at `c.stroke(rect)`: `entry_colors_false`, `entry_colors_true`, `pending_path`,
  `stroke_global_alpha`, `stroke_implicit_copy`, `stroke_implicit_normal`, `stroke_placement`,
  `stroke_rect_empty`, `stroke_rect_infinite`, `stroke_rect_negative`, `stroke_rect_null`,
  `stroke_smaller_than_width`.
- Build error at `cgContext.stroke(rect)`: `legacy_default_colors`, `stroke_line_settings`.
- Build error at `setLineJoin`: `stroke_combined_settings`, `stroke_dash_phase`,
  `stroke_join_settings`. At `setLineDash`: `stroke_dash_settings`.

Blend modes. Build error at `CGBlendMode.multiply`, which the backlog line
`CoreGraphics/BlendModesOnTarget` adds:
`fill_explicit_mode`, `fill_explicit_state`, `stroke_explicit_mode`, `stroke_explicit_state`.

Other areas' members.

- `stack_stroke_colors`: build error at `CGContext.stroke(_:)`
  (`CoreGraphics/StrokeOnTarget`, above).
- `trait_formats`: build error at `UIDisplayGamut`, `UITraitCollection(traitsFrom:)`,
  `init(displayScale:)` and `init(displayGamut:)`, which `UIKit/UITraitCollection` does not declare.
  The oracle records scale 1, 2, 3 retained and unset 3; range automatic, standard, extended for
  unset, sRGB, P3 (U4). `init(for:)` on the target gives scale 3 and automatic for every trait
  collection it can build.

Encoders.

- `png_header`: only the chunk lists differ; depth, color type, decoded image, samples and repeat
  equality agree (U33). For the 8-bit ranges the oracle records
  `IHDR,sRGB,eXIf,pHYs,iDOT,IDAT,IDAT,IEND` and the target writes `IHDR,sRGB,IDAT,IEND`; for the
  extended range `IHDR,iCCP,cICP,eXIf,pHYs,iDOT,IDAT,IDAT,IEND` against `IHDR,cICP,IDAT,IEND`.
  The contents of `iCCP`, `eXIf`, `pHYs` and `iDOT` are not recorded. A reader that ignores `cICP`
  takes the target's extended-range samples for sRGB.
- `jpeg_header`: at quality 0 the decoded samples differ; the encoder's quantization at each quality
  is not established. Nontransparent/opaque, first sample: oracle (0.458824, 0.243137, 0.74902),
  target (0.376471, 0.290196, 0.823529). Half-alpha sample: oracle (0.898039, 0.615686, 0.709804)
  nontransparent and (0.388235, 0.105882, 0.2) opaque; target (0.929412, 0.662745, 0.752941) and
  (0.427451, 0.160784, 0.25098).

JPEG of a half-float image. `UIImage.jpegData` and the renderer's `jpegData` trap for the extended
range, and for automatic range once wide colors are drawn. No golden settles it: `jpeg_header` and
the quality probes record the standard range only, so neither the color space of the file, its
profile nor its decoded samples are known.

## Open, not verified against the oracle (2026-12-22)

Each of these needs a new probe. This `fix` item's probe set is closed (PROMPT.md §7.6, ADR-0276;
the goal adds and changes no probe), so none has a golden. What the target does where the memo
states a choice is under "Choices the target makes" there.

- `clip(to:)` with a negative height, alone or with a negative width: no golden has samples inside
  and outside the standardized rectangle. The recorded case is a negative width (`clip_rect_negative`).
  The target leaves the clip for a negative height too.
- `jpegData` at qualities 0.1, 0.8, 0.9 and 0.99: the sampling factors are not recorded, and the
  quantization tables are recorded at no quality. The target's chroma sampling and quality mapping
  are choices.
- `pngData`: the bytes of `eXIf`, `pHYs` and `iCCP`, and the header and chunks for a closure that
  draws nothing, are not recorded.
- Automatic range: the image format after a fill with an extended sRGB component just outside 0...1
  (1.001, -0.001), and after a closure that only calls `cgContext.clear`, is not recorded.
- A renderer inside `UIGraphicsBeginImageContext`: whether the outer context is current after
  `renderer.image` when its closure calls `UIGraphicsPopContext()` or `UIGraphicsEndImageContext()`
  is not recorded.
- Automatic range, in-range colors: `png_header` samples `c.fill` for both opacity values through
  PNG decoding (memo U33), but traps on the target at its extended case (see "Encoders" above). No
  golden has samples after `cgContext.fill` or a filled path in an automatic-range renderer.
- `UIColor.set()`, `setFill()` and `setStroke()` with no current context: whether each call returns
  is not recorded. On the target each returns and changes nothing.
- `jpegData` in the extended range, and in automatic range after a wide-color fill: the frame
  header, the presence of an `APP2` ICC profile, the decoded image's color space and layout, and the
  samples of an in-sRGB and a Display P3 red fill at quality 1 are not recorded.
- `pngData` of an extended-range fill outside the Display P3 gamut (extended sRGB (1.2, -0.2, 0.5))
  and of a half-alpha Display P3 fill: the decoded image's color space and its samples in a Display
  P3 context are not recorded. `png_header` records the extended range with in-sRGB fills only, and
  the target traps there (see "Encoders" above).
