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

## Oracle answers

The following observations come from the public LayerRender goldens.

- U1. Receiver coordinate placement. `root_coordinates` uses a nonzero
  bounds origin, nonzero position, off-center anchor and scaled receiver with
  a contrasting child. The diagonal samples at 4 and 12 are clear, at 30
  green and at 48 red; every sample at 60 or above is clear. This agrees
  with drawing the receiver in its own unshifted bounds coordinates, with
  its position, anchor and transform having no effect on the rendering.
- U2. Interaction of context global alpha and blend mode with layer opacity.
  `context_global_alpha` and `context_copy_blend` render overlapping
  children at receiver opacity 0.5 into a blue destination. With global
  alpha 0.5, the first child reads (130,44,127,255) in RGBA bytes, the overlap
  and second child read (2,150,127,255), and uncovered pixels retain
  (4,51,255,255). These samples agree with replacing the context alpha with
  the receiver's opacity for the group composite. With copy blend, the
  first child reads (128,19,0,128), and both overlap and second child read
  (0,125,0,128). All uncovered samples are zero, including the sample
  beyond the receiver's bounds. This agrees with copying the group over
  the entire context clip.
  For an opaque receiver, U2 remains unspecified. The public probes
  `context_alpha_opaque_receiver` and `context_copy_opaque_receiver` draw
  a yellow receiver background, a red child at opacity 0.25 and an
  overlapping green child with color alpha 0.5 into a blue destination.
  The parent-only, first-child, overlap, second-child and outside samples
  distinguish whether the context state applies to each background or to
  a composite of the tree, whether the translucent child's opacity replaces
  or multiplies the context alpha, and how far copy blending clears the
  destination. Oracle answers for these probes are pending.
- U3. Rendering nonfinite opacity. `opacity_nan`,
  `opacity_positive_infinity` and `opacity_negative_infinity` assign the
  respective values after setting opacity to 0.5. All three retain the
  assigned nonfinite value. NaN and negative infinity give clear pixels
  at every sample. Positive infinity gives opaque parent red and child green
  at their respective samples and clear outside. Together with the finite
  out-of-range samples in SolidColorViews U4, these observations support
  omitting nonpositive and NaN opacity and painting at full opacity for
  values greater than one.

Holdout coverage repeats receiver coordinate placement and context global
alpha interaction using other geometry and colors.
