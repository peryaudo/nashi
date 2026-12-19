<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/LayerRender

The [render(in:) reference](https://developer.apple.com/documentation/quartzcore/calayer/render(in:))
describes drawing the model layer tree in the receiver's coordinates. The
[CALayer memo](CALayer.md) specifies the layer-to-parent affine mapping and
back-to-front child order. The public observations for solid-color drawing are
in [SolidColorViews](../UIKit/SolidColorViews.md), including its oracle answers
U1–U10 and U14–U17.

## Rendering model

- Use the affine map `position + transform(p - anchor)` for each descendant,
  where `anchor = bounds.origin + anchorPoint * bounds.size` (CALayer U7–U8).
  Draw the background in the layer's bounds before drawing the children.
- Clip descendants to the transformed bounds when `masksToBounds` is true
  (SolidColorViews `clip_colorless_0`, `clip_offset_rotated`, `clip_intersection_0`).
- Skip a hidden subtree (`hidden_case_5`). Compose a translucent subtree before
  applying its opacity (`alpha_group_3`, `alpha_group_5`, `alpha_nested_4`,
  `alpha_root_1`). Negative and above-one opacity are stored unchanged but
  render as zero and one respectively (`alpha_out_of_range_0`, `alpha_out_of_range_1`).
- The rectangular clip uses the context's transform at the moment of clipping,
  and intersects previous clips. See [BitmapContext](../CoreGraphics/BitmapContext.md)
  U20 and U22. The group opacity uses a transparent intermediate bitmap, as
  described in [BlendModes](../CoreGraphics/BlendModes.md), U7–U9.

This item covers solid backgrounds with affine descendant transforms and
rectangular clips. Curved bounds, borders, non-affine transforms, and image
contents require their own rendering work. No direct LayerRender probe set
exists in the public area; the cited observations use view-backed layers.

## Not probed

- Direct root rendering with a nonzero bounds origin, nonzero position, an
  off-center anchor and an affine transform: sample the background and a
  contrasting child against a context with the identity CTM. The snapshot
  observation `sample_offset_bounds` measures the view-relative result, so the
  implementation places the receiver's bounds origin at context origin.
- Direct rendering into a context with an existing global alpha of 0.5 or
  blend mode copy, with overlapping children and layer opacity 0.5: record
  interior and uncovered samples to establish how context state combines with
  layer opacity.
- Rendering opacity NaN and signed infinities: assign them to a colored parent
  with an opaque child, then record stored opacity and interior samples.
