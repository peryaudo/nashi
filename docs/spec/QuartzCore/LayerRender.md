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
contents require their own rendering work.

## Unspecified

The following direct-render observations in the LayerRender public area
await oracle answers. The examples above use view-backed layers.

- U1. Receiver coordinate placement. `root_coordinates` uses a nonzero
  bounds origin, nonzero position, off-center anchor and scaled receiver with
  a contrasting child. Samples distinguish drawing in zero-based bounds,
  unshifted receiver coordinates, and transformed parent coordinates.
- U2. Interaction of context global alpha and blend mode with layer opacity.
  `context_global_alpha` and `context_copy_blend` render overlapping
  children at receiver opacity 0.5 into a blue destination. Samples include
  the first child alone, their overlap, the second child alone and uncovered
  destination, distinguishing subtree composition from per-child blending.
- U3. Rendering nonfinite opacity. `opacity_nan`,
  `opacity_positive_infinity` and `opacity_negative_infinity` assign the
  respective values after setting opacity to 0.5 and record the stored value
  together with parent-only, child and outside samples.

Holdout coverage repeats receiver coordinate placement and context global
alpha interaction using other geometry and colors.
