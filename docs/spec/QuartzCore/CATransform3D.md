<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/CATransform3D

Spec memo for `CATransform3D`, the identity constant and the thirteen functions that make, combine,
test and convert transforms. Statements are own-words summaries of the cited pages; what is derived
from them is marked as derived. The oracle observations are recorded below.

## Sources

Read 2026-12-18, one page at a time, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`Q` stands for `https://developer.apple.com/documentation/quartzcore`.

| Tag | Page |
|---|---|
| [T] | Q/catransform3d |
| [M] | Q/catransform3d/m11 and Q/catransform3d/m34; the other fourteen from the list [T] gives |
| [init] | Q/catransform3d/init() |
| [initM] | Q/catransform3d/init(m11:m12:m13:m14:m21:m22:m23:m24:m31:m32:m33:m34:m41:m42:m43:m44:) |
| [simd] | Q/catransform3d/init(_:)-6awvy, Q/catransform3d/init(_:)-6euzs |
| [Fn] | Q/transforms (the list of the functions) |
| [Id] | Q/catransform3didentity |
| [MkT], [MkS], [MkR] | Q/catransform3dmaketranslation(_:_:_:), catransform3dmakescale(_:_:_:), catransform3dmakerotation(_:_:_:_:) |
| [Tra], [Sca], [Rot] | Q/catransform3dtranslate(_:_:_:_:), catransform3dscale(_:_:_:_:), catransform3drotate(_:_:_:_:_:) |
| [Con], [Inv] | Q/catransform3dconcat(_:_:), catransform3dinvert(_:) |
| [IsI], [Eq], [IsA] | Q/catransform3disidentity(_:), catransform3dequaltotransform(_:_:), catransform3disaffine(_:) |
| [MkA], [GetA] | Q/catransform3dmakeaffinetransform(_:), catransform3dgetaffinetransform(_:) |
| [G] | Core Animation Programming Guide, "Layers Can Be Manipulated in Three Dimensions", https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide/CoreAnimationBasics/CoreAnimationBasics.html |

Observations of other areas used below come from `docs/spec/QuartzCore/CALayer.md` (its U18 and U19)
and `docs/spec/CoreGraphics/CGAffineTransform.md`.

## Scope

In this area: the 35 `api-docs/QuartzCore.json` entries of `QuartzCore/CATransform3D`, all declared in
`Sources/QuartzCore/QuartzCore.swift`.

- The C-style functions are the only way the pages offer to make and combine these transforms: the
  structure has no such members. They are therefore declared, unlike those of `CGAffineTransform`.
- `CATransform3DIdentity` has the kind `property` in the entries, as the global constants of
  `Foundation` have. The page declares it with `let`, which is also the implemented declaration.
- [T] lists `BitwiseCopyable` and `Sendable`, besides the implicit `Copyable` and `Escapable`. The type is
  not listed as `Equatable`, `Hashable` or `Codable`: probes compare its fields.
- The module re-exports `CoreGraphics`, because its signatures use `CGFloat` and
  `CGAffineTransform`. U1 asks whether importing `QuartzCore` alone suffices on the oracle.

Not in this area: the two initializers from `simd` matrices [simd], the `NSValue` members and the
transform key paths (`docs/known-gaps/QuartzCore/CATransform3D.md`); `transform`, `sublayerTransform`
and the affine members of the layer (`QuartzCore/CALayer`).

## Documented behavior

The matrix
- A transform is a 4 by 4 matrix; `mij` is the entry of row `i` and column `j` [M]. It can rotate,
  scale, translate, skew and project a layer's content [T].
- A point takes part with four coordinates, each result coming from all four [G]. Translation
  stands in the fourth row [MkT], so a point is a row vector on the left of the matrix:
  `x' = x*m11 + y*m21 + z*m31 + w*m41`, and so on by columns (derived).

Making
- Identity: ones on the diagonal, zeros elsewhere [Id].
- Translation: the identity with `m41 = tx`, `m42 = ty`, `m43 = tz` [MkT].
- Scale: diagonal `sx`, `sy`, `sz`, 1 [MkS].
- Rotation: an angle in radians about a vector; a vector of length zero gives the identity [MkR].
  The page gives no matrix. Derived, with `(x, y, z)` made a unit vector, `c = cos(angle)`,
  `s = sin(angle)`, `k = 1 - c`, and the sign chosen so that a turn about `(0, 0, 1)` agrees with
  `CGAffineTransform(rotationAngle:)`:

  | | column 1 | column 2 | column 3 |
  |---|---|---|---|
  | row 1 | `x*x*k + c` | `x*y*k + z*s` | `x*z*k - y*s` |
  | row 2 | `x*y*k - z*s` | `y*y*k + c` | `y*z*k + x*s` |
  | row 3 | `x*z*k + y*s` | `y*z*k - x*s` | `z*z*k + c` |

  The fourth row and column are the identity's. U6 asks for the signs.

Combining
- `CATransform3DConcat(a, b)` is the product `a * b` [Con]: a point goes through `a` first (derived).
- Translate, scale and rotate put the new operation on the left of `t`, so it acts before `t`
  [Tra], [Sca], [Rot].
- For a vector of length zero the page of `CATransform3DRotate` leaves the result undefined [Rot],
  while that of `CATransform3DMakeRotation` promises the identity [MkR].
- `CATransform3DInvert` returns a matrix without an inverse as it was [Inv].

Tests
- `CATransform3DIsIdentity` tells whether `t` is the identity [IsI]; `CATransform3DEqualToTransform`
  whether two transforms are exactly equal [Eq]. Neither page names a tolerance.
- `CATransform3DIsAffine` tells whether an affine transform can express `t` exactly [IsA]. Derived:
  `m13`, `m14`, `m23`, `m24`, `m31`, `m32`, `m34` and `m43` are 0 while `m33` and `m44` are 1.

Conversions
- `CATransform3DMakeAffineTransform(m)` has the effect of `m` [MkA]. Derived: `m11 = a`, `m12 = b`,
  `m21 = c`, `m22 = d`, `m41 = tx`, `m42 = ty`, the rest from the identity. The layer's setter stores
  exactly this (`CALayer.md`, U18, golden `setAffineTransform_matrix`).
- `CATransform3DGetAffineTransform(t)` reads the same six entries back. For a `t` that is not affine
  the page leaves the result undefined [GetA]. `CALayer.affineTransform()` gave the identity in three
  such cases (`CALayer.md`, U19, golden `affineTransform_depth`); that is the layer's method, and
  does not tell what this function does.

## Unspecified: confirm with a probe

Record the sixteen entries row by row as numbers. Record bits as well, under a key of their own, only
where the item asks for them, so that a difference of rounding does not hide the value.
Below, `D` is a matrix of sixteen different nonzero entries with an inverse.

Declarations
- U1. The type of each entry: bind `\CATransform3D.m11` to `WritableKeyPath<CATransform3D, CGFloat>`,
  the same for the other fifteen; bind the initializer and each function to its function type. Use
  `CGFloat` and `CGAffineTransform` in a file that imports `QuartzCore` only.
- U2. Size, stride and alignment; the mirror's labels, their order, display style and child types;
  `String(describing:)`. In a probe of its own `String(reflecting:)` of the type: the module may be
  `__C`, as for `CGAffineTransform`, or `QuartzCore`. No other probe should hold a qualified name.

Making
- U3. `init()`: all sixteen entries zero, or the identity.
- U4. Translation and scale with three different arguments; with -0.0, NaN and infinities: each
  argument stored as given and the other entries exactly 0.0 and 1.0, or computed. Record bits for -0.0.
- U5. Vectors: lengths other than 1 ((0, 0, 5) against (0, 0, 1); (1, 2, 3)); length zero, also with
  -0.0 and with a nonzero angle; lengths whose square underflows (1e-200 in one component) or
  overflows (1e200), which tell a guarded normalization from `sqrt(x*x + y*y + z*z)`: the rotation,
  the identity, or NaN. A subnormal square (1e-160). An infinite and a NaN component, and an
  infinite and a NaN angle, each also with a zero vector.
- U6. Signs: rotation by `.pi/6` about each axis, about each negative axis, and by `-.pi/6`. About
  z also compare bits with `CGAffineTransform(rotationAngle:)` for the same angle.
- U7. Rounding of a rotation, with bits: `.pi/2` and `.pi` about each axis (`cos` left about 6.1e-17, or
  zero), angle 0 (signs of zero in the off-diagonal entries), `2 * .pi`, 1e-10 (does `1 - c` vanish, as
  opposed to a half-angle form `2*sin(angle/2)^2`, which keeps about 5e-21; `m12` for the vector
  (1, 1, 0) is half of that or zero, since `z*s` is zero there), and angle 1 about (1, 2, 3). The last one is to be compared with
  the candidates: division by the length against multiplication by its reciprocal, products
  rounded once or twice, and the half-angle form. Record all nine entries.

Combining
- U8. `CATransform3DConcat` of two matrices of the kind of `D`, in both orders; with the identity on
  each side (entries unchanged, also -0.0 and an infinity, where `0 * inf` gives NaN if every
  product is taken); of three matrices associated both ways.
- U9. How the four products of one entry are summed. With `e = 1 + 2^-27` and `f = 1 + 2^-26`,
  let the product at place `k` of the sum be `e*e`, the one at place `l` be `-f*1`, and the other two 0.
  The entry is 2^-54 when the product at `k` enters the sum without being rounded first, 0 when it is
  rounded. The twelve ordered pairs `(k, l)` give the order and the fusing. Separately, products
  1, 2^53, -2^53 and 1 in different placements tell a running sum from a sum of two pairs. Record bits,
  for an entry in each of the four columns and the four rows, since rows may be treated unequally.
- U10. The side of the operation: translate, scale and rotate on `D`, compared with
  `CATransform3DConcat(Make...(...), D)` and with the other order.
- U11. Whether the three take all the products of the concatenation or only those that matter. On
  a `t` with an infinity in the third row: `CATransform3DTranslate` with `tz` 0, `CATransform3DScale`
  by finite factors, and `CATransform3DRotate` about z. Rows 1 and 2 get NaN only if the zero products
  are taken. Also scale by -1 a `t` with zeros (signs of zero), and translate by -0.0.
- U12. The rounding in `CATransform3DTranslate`: the inputs of U9 over the four terms `tx*m1j`,
  `ty*m2j`, `tz*m3j`, `m4j`, the fourth as `-f`. For rotate, bits for angle 1 about (1, 2, 3) on `D`,
  beside the bits of the concatenation.
- U13. `CATransform3DRotate` with a vector of length zero, and with the short and long vectors of
  U5, on `D`: `t` unchanged, or something else. The page promises nothing here.

Inverting
- U14. What has no inverse: scale with one zero factor; two proportional rows; all zero; a
  determinant that underflows (scale 1e-200 on all axes, and 1e-110), is subnormal, or overflows
  (1e200, 1e110); a NaN and an infinite entry, at `m11`, at `m34` and at `m41`. For each: the source
  comes back, or which entries the result has.
- U15. A determinant small by rounding only: rows (1, 2, 3, 0), (4, 5, 6, 0), (7, 8, 9, 0), (0, 0, 0, 1)
  and the same divided by 10. The source, or a matrix of huge entries, tells whether there is a threshold
  and how the determinant is computed. Scale (1e-5, 1e-5, 1e-5) and (1e-20, 1e-20, 1) must tell a
  threshold from an exact test against zero.
- U16. The arithmetic, with bits: the inverse of a translation, of scale (5, 7, 11) (1/5, or a product
  of cofactors times the reciprocal of the determinant), of a rotation about (1, 2, 3), of an affine
  matrix with six nonzero entries beside `CGAffineTransform.inverted()`, of the identity with
  `m34 = -1/500`, and of `D`. Signs of zero in the inverse of a pure scale and of a pure translation.
  Whether an affine matrix takes a path of its own: compare the inverse of the affine matrix with
  that of the same matrix with `m34` 1e-300.

Tests
- U17. `CATransform3DIsIdentity`: the constant, `init()`, each of the sixteen entries in turn changed
  by the smallest step (`nextUp` of 1, the least nonzero value for 0), one zero replaced by -0.0, a NaN
  entry, a rotation by 0 and by `2 * .pi`, a translation undone by its inverse.
- U18. `CATransform3DEqualToTransform`: each of the sixteen entries in turn one step apart; 0.0 against
  -0.0; a NaN entry against itself, in two copies and in the same variable (a comparison of
  bytes would tell the first apart and find the second equal).
- U19. `CATransform3DIsAffine`: the identity with each of the sixteen entries in turn changed to 2 (or
  0.5), then each of the ten entries of the derived rule changed by the smallest step; -0.0 in a zero
  entry; NaN in `m11`, which is free, and in `m13`, which is not; a homogeneous multiple of an affine
  matrix (all entries doubled, `m44 = 2`).

Conversions
- U20. `CATransform3DMakeAffineTransform` of six different components, of the identity, and of
  -0.0, NaN and infinite components: stored as given, or computed.
- U21. `CATransform3DGetAffineTransform` of the result of U20 (the same six back); of matrices that are
  not affine, one for each of the ten entries of the derived rule, with six different free entries:
  the six entries copied, the identity, or a projection that divides by `m44` (use `m44 = 2`).

## Probe coverage

The compile probes cover all 35 declarations (U1), importing QuartzCore and ProbeKit.
The public value probes cover U2–U21: layout and reflection, initialization and
field mutation, makers and operation order, numerical boundaries and arithmetic
rounding, inversion and singularity, the three predicates, and affine conversions.
The holdout samples memberwise initialization and field mutation, translation,
scaling and rotation (including signed zero, nonfinite inputs and unusual axes),
composition and inversion, predicates, and both affine conversions with different inputs.
The public goldens establish the expected values for these probes.

## For the implementer

- U2 records `__C.CATransform3D`. The qualified name remains a conformance observation and
  `reflected_type` stays unchanged. Following ADR-0248 and the precedent in
  `CoreGraphics/CGAffineTransform`, matching this name awaits the imported C-type representation;
  see the area's known gaps. The layout, mirror fields and unqualified value description are
  observed independently.
- The public observations below establish the numerical behavior for the implementation.

## Oracle observations

- U1: the compile goldens accept the declared signatures and conformances.
- U2: `memory_layout`, `mirror_fields` and `described_value` record size and stride 128, alignment 8 and the sixteen
  stored properties in declaration order. `reflected_type` records `__C.CATransform3D`.
- U3: `default_initializer` records sixteen positive zeros.
- U4: `make_translation_special` and `make_scale_special` record direct storage of the arguments,
  including negative zero and nonfinite values, with the remaining entries from the identity.
- U5: `rotation_vector_length` records identity for zero, underflowing and subnormal squared lengths,
  and cosine on each diagonal spatial entry for an overflowing squared length. `rotation_nonfinite`
  records NaNs for an infinite or NaN vector component, with unaffected finite diagonal entries
  for the infinite component. A nonfinite angle on a zero vector produces the identity.
- U6–U7: `rotation_axis_signs`, `rotation_negative_angle` and `rotation_affine_bits` confirm the
  signs of the derived rotation matrix. `rotation_rounding` records exact zero or unit sine/cosine
  at quarter turns and an identity for the small mixed-axis angle. The mixed-axis rotation at
  angle one records all nine spatial entries in bits.
- U8–U9: `concat_order`, `concat_association` and `concat_identity` confirm the multiplication order
  and show that identity multiplication can propagate infinity into NaNs. `concat_fused_products`
  and `concat_sum_order` establish an ordinary first product followed by three fused additions in
  ascending term order.
- U10–U13: `translate_side`, `scale_side`, `rotate_side` confirm left composition.
  `scale_signed_zero` and `scale_nonfinite` show independent scaling of the first three rows;
  `translate_signed_zero` and `translate_nonfinite` show that translation changes only row four.
  `translate_fused_products` and `translate_sum_order` establish a sum starting with the original
  fourth row, followed by fused additions of the three spatial rows. `rotate_side` records the
  same bits as left concatenation. `rotate_vector_length` returns the original matrix for zero
  and underflowing vectors, and a cosine-scaled spatial part for an overflowing vector.
- U14–U16: `invert_determinant_range` records the original matrix for an underflowing determinant,
  infinite diagonal and NaN off-diagonal entries for a subnormal determinant, and nonfinite results
  for overflowing determinants. Small normal determinants are inverted. `invert_singular_rows`
  returns the exact singular matrices unchanged but returns large entries for the decimal matrix.
  `invert_nonfinite` records NaN propagation. `invert_affine_path` agrees with the CoreGraphics
  inverse for the affine input, and has signed zeros and perspective terms for the non-affine input.
  `invert_scale`, `invert_rotation`, `invert_perspective` and `invert_dense` give inverse bits.
- U17–U19: `identity_each_field`, `equal_each_field`, `affine_each_field` and `affine_each_step`
  confirm exact comparisons. `identity_special`, `equal_special` and `affine_special` show that
  negative zero compares equal to zero and NaN fails comparisons of constrained entries. NaN in
  an unconstrained affine entry does not affect the affine test.
- U20–U21: `make_affine_distinct`, `make_affine_special`, `get_affine_roundtrip` and
  `get_affine_nonaffine_fields` confirm direct copying of the six entries, including when the
  input is non-affine and has a nonunit homogeneous coordinate.

## Additional oracle observations

- `rotation_normalization_cutoff` records identity for coordinate and mixed axes at every
  tested length through 1e-10, including around the normal/subnormal squared-length boundary.
  At 0.5 and near one the axis is normalized. At the squared-length overflow boundary the
  finite side normalizes and the overflowing side produces cosine on all three spatial diagonal
  entries. The mixed-axis result at the finite overflow neighbor also confirms reciprocal-length
  multiplication.
- `rotation_small_angle_cutoff` records identity through 1e-7 and rotation from 1e-6 through
  1e-4, for either sign and for both coordinate and mixed axes. The suppressed sine is positive
  zero even for negative angles. `rotation_cardinal_neighbors` records exact cardinal sine and
  cosine bits for the tested quarter, half, three-quarter and full turns and their immediately
  adjacent representable angles, for coordinate and mixed axes. The mixed-axis half-turn
  diagonal bits are consistent with the fused form `v*v + c*(1-v*v)` (where `v` is the
  corresponding normalized axis component), which also agrees with the other tested rotations.
- `concat_nonfinite_affine` records NaNs from multiplication by fixed zero entries in affine
  operands. The general four-product concatenation applies to affine matrices as well.
- `rotate_nonfinite_zero_angle` records the result of identity concatenation for either signed
  zero angle and all three tested axes, with propagation of nonfinite entries and loss of the
  original negative zero. Even a rotation constructed as identity takes the concatenation path.

## Observations at the cutoffs and of dense inverses

- `rotation_snapping_ulp_boundary`: the cutoff near a cardinal angle applies to the value of the
  sine or cosine, not to the angle. The evidence is the pair at `.pi / 2 - 1e-7` and `.pi / 2 + 1e-7`:
  the cosines are 1.0000000011961889e-07, which is kept, and -9.999999999715422e-08, which becomes
  positive zero. The largest magnitude recorded as suppressed is 9.999999999999982e-08 (the sine of
  1e-7), so the cutoff lies between that and 1.0000000011961889e-07; 1e-7 is the round
  number inside (derived). `Float.ulpOfOne` is excluded: it and its neighbors are kept.
  Where one of the two is suppressed the other is exactly 1 or -1, though its unsuppressed value
  is 0.999999999999995. The same holds near 0, `.pi / 2` and `.pi`, for both axes tested.
- `rotation_axis_ulp_boundary`: every axis up to length 1e-7 in a coordinate direction, and (1e-7, 1e-7, 0)
  in a mixed one, gives the identity; every axis from 1e-6 up is normalized. In squared length
  the identity reaches at least 2e-14, and normalization begins at or below 9.999999999999998e-13 (the
  axis (0.6e-6, 0.8e-6, 0)). The square root of `CGFloat.ulpOfOne` is not the cutoff. The entries of
  one mixed direction differ in their last bits between lengths, so the rounding of the
  normalization is visible.
- `invert_dense_cancellation`: the inverses are not correctly rounded. Against the exact rational
  inverse of the stated inputs the largest relative error of an entry is between 5e-9 and 3e-6,
  depending on the matrix. Inverting the transpose does not give the
  transpose of the inverse bit for bit: no entry agrees for three of the four matrices, and
  eight of sixteen agree for the third. The order of the operations is therefore observable, and a
  candidate must reproduce the bits of all twelve records.

## Cutoff neighbor observations

- `rotation_axis_cutoff_neighbors` records identity up to the squared-length encoding
  `3d719799812dea0f` and rotation from `3d719799812dea10` for the tested mixed axes.
  The coordinate axis first rotates at `3d719799812dea11`. The square roots of both
  rotating encodings round to 1e-6, while the square root of the identity encoding is
  smaller. The implementation therefore compares the computed length with 1e-6
  before normalizing. The mixed axes also rule out a cutoff on the largest component.
- `rotation_sine_cutoff_neighbors` records suppression through angle encoding
  `3e7ad7f29abcaf54`. At magnitude `3e7ad7f29abcaf55` the sine is returned with magnitude
  `3e7ad7f29abcaf48` (1e-7 exactly), for either sign. The comparison is strict,
  consistent with `rotation_snapping_ulp_boundary` for sine and cosine.

The general inverse uses a cofactor expansion with one product of each two-by-two
minor rounded before the fused difference, followed by the ordered accumulation
of the three terms. The order depends on the excluded row and column. The determinant
is the difference of two fused two-product sums along the first row, with the final
inverse entries multiplied by its reciprocal. This candidate is derived from
`invert_dense_cancellation` and `invert_singular_rows` (including the decimal singular
matrix's nonzero rounded determinant).

## Target verification

`make build` completed with zero errors and warnings. The target conformance judge
reported 113/114 public probes passing, with `reflected_type` differing in its
importer-module qualification (see `docs/known-gaps/QuartzCore/CATransform3D.md`).
This includes `rotation_axis_ulp_boundary`, `rotation_snapping_ulp_boundary`,
`rotation_axis_cutoff_neighbors`, `rotation_sine_cutoff_neighbors` and all twelve
records of `invert_dense_cancellation`.
