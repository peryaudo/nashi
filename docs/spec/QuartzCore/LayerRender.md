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
contour applies to empty bounds (U22), and at unit context scale positive
radii outside the finite single-precision range render as positive infinity
(U23). The exterior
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

## Extreme rendering oracle answers

- U4. In `extreme_radius_powers_background`, all eleven samples are opaque
  at 2^27 and 2^28, and clear at 2^29 through 2^40. The paired clip probe
  records eleven opaque child samples at every power. In
  `extreme_radius_transition`, the local unit-scale, 40×40 background
  transition is between Double bit patterns `41b37ee32a76e643` and
  `41b37ee32a76e644` (about 327082794.464451). These adjacent values round
  to the same Float. The unscaled clips retain all eleven samples across
  this transition, and at scale 16/radius retain only the center sample;
  the corresponding unmasked children retain all eleven samples.
  `extreme_radius_geometry_background` and its clip counterpart show
  that at 2^27, 2^30, 2^32, 2^35 and 2^40, reciprocal-radius scaling
  retains the center background and clip sample and clears the ten
  exterior samples, for all three tested origin and width combinations.
  At unit scale, each background is opaque at 2^27 and clear at the four
  larger powers, while each clip retains all samples. The background
  omission therefore depends on device-space geometry, and the clip can
  retain a contour whose background is omitted. These observations do
  not establish the exact transition for other geometry or the numeric
  operation that produces it. The target models the transition as a limit
  on either axis of the rounded contour's device-space control bounds. For
  the centered 40-point square at unit scale, the span is twice the radius
  minus 40, so the adjacent radii imply a first excluded span of
  654165548.9289021. This is a working model of the local measurement;
  refining the transition at other geometry would test the span rule.
- U5. The `geometry_receiver_position_*`, `geometry_receiver_anchor_*`,
  `geometry_receiver_affine_scale_*` and `geometry_receiver_affine_translation_*`
  goldens retain the sampled ordinary receiver coverage across the extreme
  values, consistent with U1. The descendant position, anchor and affine
  translation series record clear samples. The descendant affine scale
  series records ordinary-color horizontal coverage at both signs of 2^24
  and clear samples at both signs of 2^31 and 2^40, greatest finite values,
  signed infinities and NaN. The exact finite transition is unmeasured.
- U6. `geometry_receiver_bounds_origin_positive_infinity` and its negative
  counterpart record the overflowing child with and without masking and no
  red background, for radius zero and 8. Finite extreme receiver origins
  also omit red background but masking clears the child samples.
  `geometry_receiver_bounds_size_positive_infinity` records no red for
  radius zero and no child when masked. At radius 8, sample (12,12) is red
  with and without masking, and the masked child is absent. Negative infinite
  width standardizes to negative infinite origin, leaving the child
  unmasked. The target omits corners with nonfinite centers when building a
  rounded contour and ignores masks whose bounds origin is nonfinite.
- U7. The receiver finite bounds-size series paints red at positive 2^24,
  omits red at positive 2^31 and 2^40 and the greatest finite width, and
  retains clipping of the child to the remaining finite sides. Descendant
  finite bounds sizes at either sign of 2^24 likewise paint red, with no
  observed blue samples; both signs of 2^31 and 2^40 are clear. The
  `geometry_descendant_bounds_origin_greatest_positive` and negative
  counterpart record red at five samples for an unmasked radius-zero
  descendant, and clear samples for the other three radius/mask combinations.
  The target preserves a rectangular fill's stored extent when addition of
  the origin would otherwise collapse it, while clipping uses the original
  contour. The separate limits of large-coordinate fill and clip remain
  to be determined.

## Extreme rendering probes

The following public probe additions address the transition in SolidColorViews
U24 and rendering of extreme geometry. Oracle goldens are recorded at
`2125f5e9e2`. The target run for QuartzCore/CornerRadiusExtremes reported
81/81 PASS.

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

## Pending transition refinements

These new public probes await oracle observations. They measure local
transitions rather than assuming the working span and coordinate rules
described in U4 and U7.

- The `extreme_radius_transition_wide` and
  `extreme_radius_transition_narrow` probes retain the 40-point height
  and original bounds origin at widths 80 and 24 respectively. The
  `extreme_radius_transition_shifted` probe uses the original 40×40 size,
  shifts the bounds origin by radius/8 and compensates for that shift in
  the context translation.
- `extreme_radius_transition_scale_half` and
  `extreme_radius_transition_scale_double` use the original 40×40
  geometry at fixed context scales 0.5 and 2. The
  `extreme_radius_transition_reciprocal_scale` probe uses scale
  16/radius, preserving the approximate sampled device extent as the
  radius changes. Each variant samples every power from 2^27 through
  2^40, records whether a drawn-to-absent background bracket exists,
  and bisects the first bracket to adjacent Double bit patterns.
  Background, clipped child, and unmasked child samples at each power
  and near each measured transition distinguish contour coverage from
  loss of child drawing. The child spans the fixed viewport at each
  scale. All contexts remain 64×64.
- `extreme_radius_transition_reciprocal_float_range` makes the same
  reciprocal-scale measurements at selected powers from 2^40 through
  2^129, including the powers immediately below and above the finite
  Float exponent limit. This independently tests whether reciprocal
  scaling still retains coverage when the stored radius exceeds Float
  range.
- `rectangular_fill_transition` sweeps a radius-zero rectangle of
  height 32 and origin (8,8) through widths 2^24 to 2^31 at unit scale,
  keeping part of the rectangle inside a 64×64 bitmap at every extent.
  It records background and masked-child coverage at each power and
  bisects the first draw-to-absence bracket to adjacent Double values.
  `rectangular_fill_centered_transition` repeats the sweep with the
  horizontal origin equal to minus half the extent, through 2^33. Its
  endpoints grow in both directions, distinguishing a width limit from
  an absolute coordinate limit. Both probes record exact bit patterns
  and samples on either side of a measured boundary, or record that no
  bracket was observed.
