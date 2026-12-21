<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/LayerRender

The [render(in:) reference](https://developer.apple.com/documentation/quartzcore/calayer/render(in:))
describes drawing the model layer tree in the receiver's coordinates. The
[CALayer memo](CALayer.md) specifies the layer-to-parent affine mapping and
back-to-front child order. The public observations for solid-color drawing are
in [SolidColorViews](../UIKit/SolidColorViews.md), including its oracle answers
U1–U18.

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
  described in [BlendModes](../CoreGraphics/BlendModes.md), U7–U9. Beginning
  and ending the group push and pop the context graphics-state stack, including
  intervening saves and restores (BlendModes U20).

Solid backgrounds support affine descendant transforms and rectangular or
rounded clips. For finite positive corner radii the background and clip use the
unclamped nonzero-winding rounded contour described in SolidColorViews U11
and U13. A finite negative radius uses a rectangle (U12–U13). Nonfinite
radii omit the background, with rectangular clipping for negative infinity and
no additional clip for NaN or positive infinity (SolidColorViews U21). The same
contour applies to empty bounds (U22), and positive radii outside the modeled
finite single-precision range render as positive infinity (U23). The exterior
antialiasing of oversized radii remains unresolved in that memo. Borders,
non-affine transforms, nonzero descendant `zPosition`, and image contents
require their own rendering work.
Rendering a visible child with nonzero `zPosition` traps until depth ordering
is implemented, as described in [CALayer](CALayer.md).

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
  For an opaque receiver, the public probes
  `context_alpha_opaque_receiver` and `context_copy_opaque_receiver` draw
  a yellow receiver background, a red child at opacity 0.25 and an
  overlapping green child with color alpha 0.5 into a blue destination.
  With global alpha 0.5, the parent-only, first-child, overlap, second-child
  and outside samples read (129,151,127,255), (161,123,95,255),
  (121,154,71,255), (97,175,95,255), and (4,51,255,255) in RGBA bytes.
  These agree with drawing each background under the context alpha, while
  the translucent child's group replaces that alpha with 0.25. With copy,
  the first-child sample is (64,10,0,64), both overlap and second-child
  samples are (0,125,0,128), and the parent-only and outside samples are
  clear. This agrees with the translucent child's group copying across the
  context clip, followed by the second child's background copy.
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

## Pending oracle observations

The following public probe additions address the transition in SolidColorViews
U24 and rendering of extreme geometry. Their results are still pending.

- The paired `extreme_radius_powers_*` probes use each power from 2^27 through
  2^40 on a 40×40 receiver with a fixed 64×64 bitmap. One draws the
  background alone; the other uses a colorless clipping receiver with a
  blue child extending past the sampled contour. The
  `extreme_radius_adjacent_*` pairs sample adjacent Float and CGFloat values
  and the Float midpoints and their immediate CGFloat neighbors at each
  power. `extreme_radius_transition` locates an adjacent pair of powers
  whose center coverage changes from drawn to absent, then bisects their
  positive Double bit patterns in at most 64 steps. It records the exact
  adjacent Double bit patterns and samples both background and clipping
  at neighboring radii, including Float rounding boundaries. This locates
  a local transition within a sampled bracket even if coverage is not
  globally monotone. If no such power pair exists, the probe records that.
- The paired `extreme_radius_geometry_*` probes independently change the
  bounds origin and width at selected powers, and render at unit scale
  and at 16 divided by the radius. Both use an unchanged 64×64 bitmap.
  The context translates the bounds origin back to the same device
  location. With a large child spanning the fixed bitmap at reciprocal
  scale, exterior controls separate a retained contour from an omitted
  clip. The clipping probe records unmasked rendering using the very same
  child dimensions as a control for coordinate limitations on the child.
- The public `geometry_receiver_*` and `geometry_descendant_*` probes
  independently vary bounds origin, bounds size, position, anchor point,
  affine translation, and affine scale. Each uses a fixed 64×64 bitmap,
  an opaque red layer and an overflowing blue child. Each records stored
  bounds, position, anchor point, affine matrix components and clip flag,
  whether rendering returned, and interior, overflow and exterior RGBA
  samples. Radius zero and radius 8 with and without clipping distinguish
  the rectangular and rounded paths. The finite series contains both
  signs at 2^24, 2^31 and 2^40. The greatest finite magnitudes and signed
  infinities are isolated into independent probes for each component and
  receiver/descendant role. NaN is independently tested for anchor point
  and affine scale and translation. Bounds and position NaN assignments
  already ended the process in CALayer U47, so those setters are omitted.
  The bitmap dimensions remain fixed even when stored geometry is extreme.

The holdout coverage also repeats the radius geometry and scaling experiments
and the extreme-geometry rendering experiments with other input values and
geometry. Its files are under `conformance/holdout/`.
