<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CGAffineTransform

Spec memo for `CGAffineTransform`, `CGAffineTransformComponents` and `applying(_:)` of `CGPoint`,
`CGSize` and `CGRect`. Statements are own-words summaries of the cited page or source. The oracle observations are summarized below.

## Sources

Read 2026-12-18, one page at a time. `CF` is https://developer.apple.com/documentation/corefoundation
and `CGD` is https://developer.apple.com/documentation/coregraphics.

| Tag | Page |
|---|---|
| [T] | CF/cgaffinetransform and its member pages |
| [C] | CF/cgaffinetransformcomponents and its member pages |
| [App] | CF/cgpoint/applying(_:)-2afxw, CF/cgsize/applying(_:), CF/cgrect/applying(_:) |
| [Ov] | CGD/cgaffinetransform |
| [Mk] | CGD/cgaffinetransformmake(_:_:_:_:_:_:) |
| [MkR], [MkS], [MkT] | CGD/cgaffinetransformmakerotation(_:), cgaffinetransformmakescale(_:_:), cgaffinetransformmaketranslation(_:_:) |
| [Rot], [Sca], [Tra] | CGD/cgaffinetransformrotate(_:_:), cgaffinetransformscale(_:_:_:), cgaffinetransformtranslate(_:_:_:) |
| [Con], [Inv] | CGD/cgaffinetransformconcat(_:_:), cgaffinetransforminvert(_:) |
| [IsI], [Eq] | CGD/cgaffinetransformisidentity(_:), cgaffinetransformequaltotransform(_:_:) |
| [Pt], [Sz], [Re] | CGD/cgpointapplyaffinetransform(_:_:), cgsizeapplyaffinetransform(_:_:), cgrectapplyaffinetransform(_:_:) |
| [Q] | Quartz 2D Programming Guide, "Transforms", https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d/dq_affine/dq_affine.html |
| [OV] | Apple's Swift overlay, https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/CoreGraphics/CoreGraphics.swift |

The pages under [T], [C] and [App] carry a declaration and no description. The meaning of each
member is therefore taken from the page of the C function it corresponds to. The decomposition has
no C page there, so nothing read describes it. [OV] is an old release of the code Apple shipped;
it predicts an answer and does not prove what the simulator does.

## Scope

In this area: the 45 `api-docs/CoreGraphics.json` entries of `CoreGraphics/CGAffineTransform`, all
declared in `Sources/CoreGraphics/AffineTransform.swift`.

How the entries were transcribed:

- The pages write `Double` for the six stored components, for `init(a:b:c:d:tx:ty:)`, and for
  `horizontalShear` and `rotation`, while the other members take `CGFloat`. The geometry types had
  the same mixture, and their compile probes settled on `CGFloat` (`Geometry.md`, U1). The entries
  give `CGFloat` here too; U1 decides it.
- [C] lists two initializers with the labels `scale`, `horizontalShear`, `rotation`, `translation`.
  The one dated iOS 16.0 takes `CGFloat` and has a default for every argument. The undated one
  takes `Double` and has none. With `CGFloat` in both they differ only in the defaults, so one
  Swift declaration serves both entries (U2).
- Pages that name their platforms without a version have an empty `availability`.
- Requirements without a member page (`==`, `hash(into:)`, `init(from:)`, `encode(to:)`) carry
  `requirementOf` and cite the protocol's page.
- [C] lists only `BitwiseCopyable` and `Sendable` for the components type: it is not `Equatable`,
  so probes compare its fields.

Not in this area:

- The C-style functions and the constant (`CGAffineTransformMake`, `CGAffineTransformIdentity`,
  `CGPointApplyAffineTransform`, ...). Their pages show Swift declarations; the members above cover
  what they do, as decided for the geometry types. `docs/known-gaps.md` names them.
- `CGPoint.applying(_: ProjectionTransform)`: SwiftUI's.
- Conversions to and from `CATransform3D`: `QuartzCore/CATransform3D`.
- The transform members of `CGContext` and `CGPath`: `CoreGraphics/BitmapContext`.

## Documented behavior

The matrix
- A transform is a 3 by 3 matrix whose rows are `(a, b, 0)`, `(c, d, 0)` and `(tx, ty, 1)`; only the
  first two columns are stored [Mk].
- A point is a row vector multiplied from the left, which follows from that layout and from the
  order of [Con]: `x' = a*x + c*y + tx`, `y' = b*x + d*y + ty` [Mk], [Q], [Pt].

Making transforms
- `identity` changes no coordinate [Q]; [OV] builds it as `(1, 0, 0, 1, 0, 0)`.
- Translation is `(1, 0, 0, 1, tx, ty)` [MkT]; scaling is `(sx, 0, 0, sy, 0, 0)` [MkS].
- Rotation takes radians [MkR]. In the matrix convention above it is
  `(cos r, sin r, -sin r, cos r, 0, 0)`, which [Q] calls counterclockwise for axes with `y` up.
  [MkR] describes the visible direction differently for iOS and macOS; that concerns the
  orientation of the axes a drawing uses. U6 asks for the signs.

Combining
- `t1.concatenating(t2)` is the product `t1 * t2`, and the order matters [Con]. A point goes through
  `t1` first. The product is
  `a = a1*a2 + b1*c2`, `b = a1*b2 + b1*d2`, `c = c1*a2 + d1*c2`, `d = c1*b2 + d1*d2`,
  `tx = tx1*a2 + ty1*c2 + tx2`, `ty = tx1*b2 + ty1*d2 + ty2`.
- `translatedBy`, `scaledBy` and `rotated` add the operation to an existing transform
  [Tra], [Sca], [Rot]. The pages do not say on which side of the product it goes (U8).
- `inverted()` gives the transform that takes the results back to the original coordinates. A
  transform that cannot be inverted is returned unchanged [Inv]. With `D = a*d - b*c` the inverse
  is `a' = d/D`, `b' = -b/D`, `c' = -c/D`, `d' = a/D`, `tx' = (c*ty - d*tx)/D`,
  `ty' = (b*tx - a*ty)/D`.

Tests
- `isIdentity` tells whether the transform is the identity [IsI]; `==` whether two transforms are
  equal [Eq]. [OV] implements `==` with the C function of [Eq]. Neither page mentions a tolerance.

Applying
- Point: the two equations above [Pt].
- Size: a new width and height [Sz]. The page does not say what becomes of the translation (U12).
- Rectangle: the smallest rectangle that contains the four transformed corners. With only scaling
  and translation it is exactly the transformed rectangle [Re].

Components
- `init(_:)` builds a transform from a scale, a horizontal shear, a rotation and a translation;
  `decomposed()` gives such components [T], [C]. The defaults are scale `(1, 1)` and zero for the
  rest [C]. Order, signs and the treatment of mirrored or singular transforms are not described.

Coding
- [OV]: an unkeyed container with six `CGFloat` values in the order `a`, `b`, `c`, `d`, `tx`, `ty`.

## Unspecified: confirm with a probe

Record the numbers of every result. Record the bits as well, under a key of their own, only where
the item asks for them, so that a difference of rounding does not hide the value.

Declarations
- U1. `CGFloat` or `Double`: bind `\CGAffineTransform.a` to
  `WritableKeyPath<CGAffineTransform, CGFloat>`, the same for the other five, for
  `horizontalShear` and for `rotation`; bind `init(a:b:c:d:tx:ty:)` to its function type.
- U2. The two initializers of the components: a call without arguments, one with each single
  argument, and the whole initializer bound to `(CGSize, CGFloat, CGFloat, CGVector)`. Whether the
  bound form compiles, or is ambiguous, tells whether both exist with one type.
  Oracle build diagnostics on iOS 26.2 confirm ambiguity both for the typed
  initializer reference and for the four-argument call. The remaining defaulted
  calls compiled. For full component values, the probes omit translation to
  select the defaulted initializer and then assign translation. The target's
  single declaration with defaults serves the two documented entries.
- U3. Size, stride and alignment of both types, and the stored order seen by the mirror labels.
  In separate probes: `String(reflecting:)` of each type. The geometry types record the module
  `__C` there. A target type declared in Swift prints `CoreGraphics`, so no other probe should
  contain a qualified name (the mirror probes compare metatypes instead).

Making
- U4. `init()` of a transform: all six components zero, or the identity. `init()` of the components:
  scale `(0, 0)`, or `(1, 1)` as in the other initializer's defaults.
- U5. The sign of zero in the zero components of scaling, translation and rotation by `0.0` and
  `-0.0` (the component `c` of a rotation by zero is `0.0` or `-0.0`): record bits.
- U6. Rotation by `.pi/6`, `.pi/4`, `.pi/2`, `.pi`, `2 * .pi`, their negatives, 1, 1e-10 and 1e6:
  signs of `b` and `c`, and whether `cos(.pi/2)` stays about 6.1e-17 or becomes zero. Bits for
  `.pi/2` and `.pi`. Rotation by an infinity and by NaN.

Combining
- U7. `concatenating` of two transforms with twelve different components, in both orders; with
  `identity` on each side; of three transforms, associated both ways.
- U8. The side of the added operation: `t.translatedBy(x:y:)` against
  `CGAffineTransform(translationX:y:).concatenating(t)` and against `t.concatenating(...)`, with `t`
  a rotation and a nonuniform scale with translation; the same for `scaledBy` and `rotated`.
  Distinguish direct row multiplication in `scaledBy` from prepended matrix
  multiplication by observing signed zeros, their decomposition angle, and
  an infinite entry in the second row.
- U9. Whether a sum of products is rounded once or twice. With `e = 1 + 2^-27` and
  `f = 1 + 2^-26`, `e*e - f*1` is 0 when each product is rounded, and 2^-54 when `e*e` enters the
  sum exactly (a fused operation). Give both products each role, once with `e*e` first and once
  second, in the components `a`, `b`, `c`, `d`, `tx`, `ty` of `concatenating`, in `translatedBy`, and
  in `applying` for a point and a size. Record bits. When there is a stored
  translation, use two cancellation cases per API, with the large product
  in each position and a nonzero translation that cancels it on both axes.
  Also record general `rotated(by:)` matrix bits for rounding of its products.

Inverting
- U10. What cannot be inverted: `D` zero by a zero scale, by proportional rows, and by underflow
  (scale 1e-200 on both axes); `D` infinite by overflow (scale 1e200 on both axes); `D` subnormal;
  a NaN or infinite component; a NaN only in `tx`. For each: the source comes back unchanged, or
  which components the result has.
- U11. The arithmetic of the inverse, with bits. Scale (5, 7): `a'` is 0.2 when `d/D` is divided
  and 0.19999999999999998 when `d` is multiplied by `1/D`. For `tx'`, scale (3, 11) with
  translation (5, 0) gives -1.6666666666666667 for `(d*tx)/D`, -1.6666666666666665 for
  `tx*(d/D)` and -1.666666666666667 for `tx*(d*(1/D))`. Add a general transform with six nonzero
  components, the rounding of `D` itself by the inputs of U9, and the sign of zero in the results
  for a pure scale and a pure translation. For `ty'`, use (2, 3, -3, 7, -9, -11),
  whose two products distinguish separately rounded, fused-first and fused-second arithmetic.
  Record the actual inverse bits and the three candidate `ty'` bit patterns.

Applying
- U12. A size under a pure translation (unchanged, or moved), under a rotation by `.pi` and a
  negative scale (negative sides kept, or made positive).
- U13. A rectangle under translation, positive scale, negative scale on one and on both axes,
  rotation by `.pi/4` and `.pi/2`, and a shear. Whether the result is standardized; whether a
  negative-size source is standardized first; whether `identity` returns a negative-size source as
  it was.
- U14. `CGRect.null` and `CGRect.infinite` under `identity`, translation, scale, rotation and a
  zero scale: returned as they are, or computed. An empty rectangle (zero width, and zero both)
  under translation and rotation: it keeps its place, or becomes null or zero.
- U15. How the extent of a transformed rectangle is computed: `x` 0.1, width 0.2 under scale 3
  and translation 0.7, with bits, against the difference of the transformed edges and against the
  scaled width. A rectangle with a NaN coordinate, and a transform with a NaN component.
  To distinguish propagating any NaN corner on an axis from skipping NaN
  corners during bounds calculation, use rectangles with infinite or NaN
  extents and a finite rectangle under a transform with an infinite scale.
- U16. Points: zero, negative, 1e308 scaled by 10, infinite and NaN coordinates (an infinite `x`
  with `c` and `b` zero tells whether `0 * inf` enters the sum as NaN).

Tests, hashing and text
- U17. `isIdentity` with `b` of `-0.0`, with `a` one step above 1, with a NaN component, of the result
  of a rotation by `2 * .pi`, and of `t.concatenating(t.inverted())` for a scale by 3.
- U18. `==` for `0.0` against `-0.0`, for one component apart by one step (each of the six in turn),
  and for a NaN component against itself. Whether transforms that are equal hash alike: record
  only comparisons, never a hash.
- U19. `String(describing:)` and interpolation of a transform and of the components (the pages list
  no description conformance, so the default form of a structure is expected), and the mirror's
  labels, display style and child metatypes.

Coding
- U20. JSON text of a transform; the calls a probe's own encoder and decoder see; decoding an array
  of five, of seven, a keyed object, and `null`: the value, or the error case and coding path.

Components
- U21. The order of composition. Build transforms from components with two nontrivial fields at a
  time (scale and shear, scale and rotation, shear and rotation, each with translation), and then
  all four. Use scale (2, 3), shear 0.5, rotation `.pi/6`, translation (10, 20). Each pair tells
  which of its two products was taken, and whether the shear fills `c` or `b`, and
  whether the translation is stored as given or passed through the rest.
- U22. `decomposed()` of `identity`, of a pure translation, of each single operation, of the results
  of U21 (does it give the same fields back), and of rotations by `.pi`, `-.pi` and 4 radians (the
  range of the angle).
- U23. `decomposed()` of mirrored transforms: scale (-1, 1), (1, -1), (-1, -1), and a mirror with a
  rotation. Which field takes the sign.
- U24. `decomposed()` of singular transforms: all zero, scale (0, 2), scale (2, 0), proportional
  rows; and of a NaN component. Which fields are zero, NaN or infinite, and whether the transform
  built from them equals the source. To distinguish the sign of the determinant from the sign of
  the computed height when choosing a reflection, probe zero first rows with negative d, both
  with and without shear, and a mirrored scale whose determinant underflows to signed zero.
  Record component bits so that signed zeros and tiny nonzero scales remain distinguishable.

## For the implementer

- The types are Swift declarations of the module, like the geometry types when they landed. The
  oracle probably reports their qualified names under `__C`; U3 decides. If it does, the probes
  that record those names stay unchanged and failing and are named in `docs/known-gaps.md`, as
  ADR-0248 decided for the geometry types.
- All declarations are implemented on the target. The target judge printed 297/299 public probes passing, with the two reflected-name probes failing for the importer-module difference.

## Probe coverage

The public compile probes bind the declarations and protocol conformances in the area inventory.
The value probes record matrix components, operation order, singular and non-finite cases,
rounding-sensitive arithmetic, geometry application, equality, hash consistency, layout,
reflection, and coding shape and container calls. Component composition and decomposition are
sampled independently, including mirrors and singular transforms. The public reflected-name
probes keep type qualification separate from other reflection observations.

The holdout set samples the same initializer, mutation, composition, inverse, application,
equality, components, reflection and coding behaviors with other values. The public oracle results now record the observations below.

## Public oracle observations

- U1: the compile probes for the six properties, component properties, and labeled
  initializer bind CGFloat. U2 is answered above.
- U3: `transform_layout` and `components_layout` give size and stride 48, alignment 8.
  The mirror probes give the stored field order. Both reflected-name probes give __C.
- U4: `default_initializer_0` and `components_initializer_0` give six zeros.
  The defaulted memberwise initializer instead uses unit scale when an argument is
  supplied (`components_initializer_2`).
- U5–U6: `scale_initializer_2` and `translation_initializer_2` preserve the supplied negative zero, with positive zeros in the other zero fields. `rotation_initializer_0/1` preserve the sign of the sine and negate it for c.
  The bit records in `rotation_initializer_4/5/9/10` retain nonzero cosine or sine
  at right angles and half turns. Infinite and NaN angles produce four NaNs (15/16).
- U7–U8: `concatenation_0/1` record matrix multiplication in the documented order.
  `translated_order_0`, `scaled_order_0`, and `rotated_order_1` show prepending.
- U9: the two rounding probes for concatenation, point and size give 2^-54 for
  the first exact product and zero for the second. Translation gives the opposite
  ordering (`translation_rounding_0/1`).
- U10–U11: `inverse_1/2/3` return the singular source, including determinant
  underflow. Overflow gives zero components (4), subnormal determinant gives
  infinities and NaNs (5). NaNs propagate through the inverse (6–8). The bit
  records of 9–11 indicate reciprocal multiplication for the linear part, and
  `inverse_rounding_0/1` show a fused first product in the determinant. The
  `tx'` bits in `inverse_0` and `inverse_10` follow the inverse linear
  coefficients with a fused second product. The bits in
  `inverse_translation_y_rounding` select a fused first product for `ty' = -tx * b' - ty * d'`: the recorded result matches
  the second candidate (round the product with d', then fuse the product
  with b'), distinguishing it from either separate rounding or fusing
  the d' product.
- U12: `size_application_0/1/2/3/4` apply the linear part and preserve signed
  dimensions. U13: `rectangle_application_0–7` and `rectangle_negative_0–3`
  give standardized transformed bounds even for identity.
- U14: all five null and infinite cases preserve the sentinel. Empty rectangles
  transform geometrically (`rectangle_empty_0_0` through `rectangle_empty_1_1`).
- U15: `rectangle_extent_rounding` gives identical bits for scaled width and
  edge difference in the sampled case, so it does not distinguish these rules.
  `rectangle_nan_source` gives four NaNs, while `rectangle_nan_transform`
  gives NaNs only on the affected axis.
- U16: `point_application_3–5` record overflow and propagation of nonfinite
  coordinates, including zero times infinity.
- U17–U18: `identity_test_0–5` and `equality_adjacent_0–5` give exact
  component comparisons, with signed zeros equal and NaN unequal
  (`equality_hash_0–2`).
- U19: `transform_text` and `components_text` show default structure descriptions.
- U20: `coding_custom_decode` and `coding_custom_encode` give an unkeyed container
  with six generic CGFloat elements. `coding_shape_0–3` show that extra elements
  are ignored, a short array fails at index 5, keyed values fail with typeMismatch,
  and null fails with valueNotFound.
- U21: `component_composition_5/6/8/11` show horizontal shear in c, followed
  by rotation, with scale applied to each row and translation stored directly.
- U22–U24: `component_decomposition_0–11` recover the sampled input components.
  `decomposition_4–6` give angles in [-pi, pi]. The reflected cases (7–10)
  put the negative sign in scale.width. The sampled nonnegative singular diagonal
  cases (11–13) give zero shear and angle. Proportional rows (14) give near-zero height and
  a large finite shear, and the NaN case (15) gives NaN scales and rotation
  with zero shear.

## Follow-up oracle observations

- U15: `rectangle_large_origin_extent` records the raw transformed origin and
  extent bits with x = 1e16, width = 1 and scale = 2. The oracle gives
  origin x = 2e16 and width zero, agreeing with transformed-edge subtraction.
  Direct extent scaling would give two.
- U24: `decomposition_zero_first_row` records the components and recomposed
  matrix of (0, 0, 3, 4, 5, 6). The oracle gives scale (0, 4), shear 0.75,
  rotation zero and translation (5, 6). Recomposing gives the original matrix.
- U23: `decomposition_reflected_x_bits` and `decomposition_reflected_y_bits`
  record raw bits for every component and every recomposed matrix entry for
  scales (-1, 1) and (1, -1). Both give scale (-1, 1). The former gives
  positive-zero rotation, shear -1.2246467991473532e-16, and negative-zero b
  in the recomposed matrix. The latter gives rotation -pi, negative-zero shear,
  and positive residual b and c of 1.2246467991473532e-16. These observations
  are consistent with shifting the angle by a signed half-turn after computing
  shear from the original angle.

## U24 sign selection

- `decomposition_negative_singular_diagonal` gives negative-zero width,
  height 7, negative-zero shear and rotation -pi for scale (0, -7).
- `decomposition_negative_singular_shear` gives negative-zero width, height 8,
  shear -0.375, rotation -pi and translation (5, -6) for (0, 0, 3, -8, 5, -6).
- `decomposition_underflow_mirror` records a negative-zero determinant and
  scale (-1e-200, 1e-200), negative-zero shear and rotation -pi.

These observations show that a negative computed height selects the reflected
decomposition even if the determinant is zero or underflows. The implementation
computes shear before flipping the scale signs and shifting the rotation.

## Component arithmetic follow-up observations

- U23: `decomposition_mirror_negative_quarter_turn` and
  `decomposition_mirror_negative_oblique` give positive rotation after
  shifting a negative initial angle by pi. The oblique case gives width
  one representable step below -5, agreeing with reconstructing the
  first-row scale by dividing b by sine when |b| > |a|. Those inputs leave
  the choice for |a| >= |b| unresolved.
- U24: `decomposition_zero_height_nonzero_numerator` and
  `decomposition_zero_first_row_horizontal_second` give zero shear even
  with nonzero horizontal numerator and zero height.
- U24: `decomposition_proportional_height_rounding` and
  `decomposition_proportional_height_rounding_integer` give positive
  residual heights matching a rounded product of -c and sine followed by
  a fused product of d and cosine. The integer case also gives width
  matching division by sine.
- U22: `decomposition_shear_numerator_rounding` gives the shear bits that
  match a rounded product of d and sine, with the product of c and cosine
  fused into it before dividing by the computed height.
- U21: `component_composition_rounding` gives matrix bits matching
  multiplication of scale.height by horizontalShear, then fusing that
  product times cosine or sine into the scaled rotation row.

## U9 translation placement

- `point_translation_cancellation_first/second` and
  `concatenation_translation_cancellation_first/second` give positive zero
  for both translation results in both placements. The products are combined
  before adding the stored translation, as in the earlier product-rounding
  observations.
- `translated_cancellation_first` gives (1, -1) while
  `translated_cancellation_second` gives positive zeros. Translation uses
  the stored translation in the sum with the first product before the second
  product is fused into the result. This matches the product order in
  `translation_rounding_0/1`.
- `rotated_general_rounding` records component bits matching a rounded
  second product followed by a fused first product, as in prepended matrix
  multiplication. The translation remains (7, -11).

## U9 first product rounding

- `translated_first_product_rounding` records the translation component bits
  of `translatedBy(x:y:)` with e = 1 + 2^-27, f = 1 + 2^-26,
  a = b = e, c = d = 0, tx = ty = -f and x = e, y = 0. The
  cancellation probes establish the accumulation order. The oracle records
  bits 0x3c90000000000000 (2^-54) on both axes, confirming that the first
  product is fused with the stored translation. Both products in
  `translatedBy(x:y:)` are therefore fused into the running translation.

## Scale arithmetic follow-up observations

- U22: `decomposition_scale_recovery_three_half_turns` gives width one
  for rotation by 3*pi, agreeing with recovery from a/cos(angle).
  `decomposition_scale_recovery_cosine` uses first row (3, 1) and gives
  width bits 0x40094c583ada5b53, matching a/cos(angle).
  `decomposition_scale_recovery_tie` uses first row (1, 1) and gives
  width bits 0x3ff6a09e667f3bcc, also matching a/cos(angle). Together
  with the earlier oblique observations these support selecting b/sin(angle)
  only when |b| > |a|.
- U8–U9: `scaled_negative_identity_bits` records negative zero in both
  b and c when identity is scaled by (-1, -1), with decomposed rotation
  -pi. `scaled_infinite_second_row` gives (4, 6, infinity, 15, 7, -11).
  These observations agree with direct row multiplication for scaledBy,
  preserving the translation and avoiding cross-row zero products.

## U15 partial NaN corner bounds

- `rectangle_infinite_width_identity` and `rectangle_infinite_width_translation`
  retain the transformed minimum corner and infinite width, with height zero.
  The y origin is zero and -7 respectively. The rectangles are empty.
- `rectangle_infinite_height_identity` gives (0, 0, 0, infinity), which
  is empty.
- `rectangle_nan_width_identity` gives (0, 0, 0, 0), which is empty.
- `rectangle_infinite_scale_at_origin` gives (NaN, 0, NaN, 20), and is
  not empty.

The mixed-corner results support computing the two adjacent corners as a
pair on each axis, with the first corner as the initial bound. A NaN in
either adjacent corner prevents the pair from updating that axis. This
also accounts for `rectangle_nan_source` and `rectangle_nan_transform`,
whose first transformed corner has NaN coordinates on the affected axes.

## U15 single NaN corner

- `rectangle_single_nan_corner` applies (1, 1, -1, 1, 0, 0) to
  (0, 0, infinity, infinity). The oracle gives origin (-infinity, 0),
  size (infinity, infinity), and false for null, infinite and empty.
  The result retains the two opposite infinite x bounds from the adjacent
  corners even though the diagonally opposite corner has NaN x.
  This supports considering the opposite corner separately, ignoring it
  when its coordinate cannot compare with the current bounds.
