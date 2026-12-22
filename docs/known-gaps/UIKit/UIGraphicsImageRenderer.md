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

- Trap at `c.stroke(rect)`: `entry_colors_false`, `entry_colors_true`, `pending_path`,
  `stroke_global_alpha`, `stroke_implicit_copy`, `stroke_implicit_normal`, `stroke_placement`,
  `stroke_rect_empty`, `stroke_rect_infinite`, `stroke_rect_negative`, `stroke_rect_null`,
  `stroke_smaller_than_width`.
- Build error at `cgContext.stroke(rect)`: `legacy_default_colors`, `stroke_line_settings`.
- Build error at `setLineJoin`: `stroke_combined_settings`, `stroke_dash_phase`,
  `stroke_join_settings`. At `setLineDash`: `stroke_dash_settings`.

Blend modes. Build error at `CGBlendMode.multiply`, which `CoreGraphics/BlendModes` adds:
`fill_explicit_mode`, `fill_explicit_state`, `stroke_explicit_mode`, `stroke_explicit_state`.

Other areas' members.

- `stack_colors`, `stack_stroke_colors`: build error at `UIColor.setFill()`, `set()` and
  `setStroke()`, which have no `api-docs` entry. The oracle records each call changing the
  current context only (U44, U49).
- `trait_formats`: build error at `UIDisplayGamut`, `UITraitCollection(traitsFrom:)`,
  `init(displayScale:)` and `init(displayGamut:)`, which `UIKit/UITraitCollection` does not declare.
  The oracle records scale 1, 2, 3 retained and unset 3; range automatic, standard, extended for
  unset, sRGB, P3 (U4). `init(for:)` on the target gives scale 3 and automatic for every trait
  collection it can build.

Encoders.

- `png_header`: traps in `UIImage.pngData()` for the extended range: there is no 16-bit encoder,
  and the profile that `iCCP` holds is not recorded. For the 8-bit ranges the oracle also records
  the chunks `IHDR,sRGB,eXIf,pHYs,iDOT,IDAT,IDAT,IEND` (U33); libpng writes `IHDR,sRGB,IDAT,IEND`.
  The contents of `eXIf`, `pHYs` and `iDOT` are not recorded.
- `jpeg_header`: at quality 0 the decoded samples differ; the encoder's quantization at each quality
  is not established. Nontransparent/opaque, first sample: oracle (0.458824, 0.243137, 0.74902),
  target (0.376471, 0.290196, 0.823529). Half-alpha sample: oracle (0.898039, 0.615686, 0.709804)
  nontransparent and (0.388235, 0.105882, 0.2) opaque; target (0.929412, 0.662745, 0.752941) and
  (0.427451, 0.160784, 0.25098).
