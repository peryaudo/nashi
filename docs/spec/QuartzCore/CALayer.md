<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/CALayer

Spec memo for `CALayer` as a model without animation (PROMPT.md §7.6 step 2). Statements under "Documented behavior" are own-words summaries of the cited pages.
The public goldens supply the oracle observations below. Rules inferred from those
observations are identified as such.

## Sources

Read 2026-12-18, one page at a time, reference pages in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`L` stands for `https://developer.apple.com/documentation/quartzcore/calayer`, `G` for
`https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide`
(the archived Core Animation Programming Guide).

| Tag | Page |
|---|---|
| [L] | L |
| [init] | L/init() |
| [initL] | L/init(layer:) |
| [frame] | L/frame |
| [bounds] | L/bounds |
| [pos] | L/position |
| [z] | L/zposition |
| [anchor] | L/anchorpoint |
| [anchorZ] | L/anchorpointz |
| [tf] | L/transform |
| [subtf] | L/sublayertransform |
| [aff] | L/affinetransform(), L/setaffinetransform(_:) |
| [subs] | L/sublayers |
| [super] | L/superlayer |
| [add] | L/addsublayer(_:) |
| [remove] | L/removefromsuperlayer() |
| [insAt] | L/insertsublayer(_:at:) |
| [insRel] | L/insertsublayer(_:below:), L/insertsublayer(_:above:) |
| [replace] | L/replacesublayer(_:with:) |
| [hidden] | L/ishidden |
| [opacity] | L/opacity |
| [bg] | L/backgroundcolor |
| [radius] | L/cornerradius |
| [masks] | L/maskstobounds |
| [bw] | L/borderwidth |
| [bc] | L/bordercolor |
| [convP] | L/convert(_:from:)-8kl76, L/convert(_:to:)-7dcke (points) |
| [convR] | L/convert(_:from:)-4kx9l, L/convert(_:to:)-tly5 (rectangles) |
| [T3] | https://developer.apple.com/documentation/quartzcore/catransform3d |
| [T3A] | https://developer.apple.com/documentation/quartzcore/catransform3dgetaffinetransform(_:) |
| [Gbasic] | G/CoreAnimationBasics/CoreAnimationBasics.html |
| [Gtree] | G/BuildingaLayerHierarchy/BuildingaLayerHierarchy.html |
| [Ganim] | G/AnimatableProperties/AnimatableProperties.html |

## Scope

The model behavior covered here includes the class, six of its conformances, `init()`, the geometry
properties, the two affine transform methods, the sublayer tree, seven appearance properties, and
the four conversions of points and rectangles. The full inventory is in `api-docs/QuartzCore.json`.

- `anchorPointZ`, `affineTransform()` and `setAffineTransform(_:)` are not named in the item's goal. They
  are here because the first enters the same matrix as `zPosition`, and the other two are views of `transform`.
- The class entry carries `"membersTranscribed": true`; further members whose behavior remains
  unspecified are listed in `docs/known-gaps/QuartzCore/CALayer.md`.
- `CATransform3D` and its functions belong to `QuartzCore/CATransform3D`, `CGAffineTransform` to
  `CoreGraphics/CGAffineTransform`, `CGPoint` and `CGRect` to `CoreGraphics/Geometry`, `CGColor` to
  `CoreGraphics/CGColor`. Probes use them without this area listing them.
- What a property looks like when drawn (the rounded corner, the border, the clip, the order
  by `zPosition`) is for `QuartzCore/LayerRender`. Here only the values held are observed.
- Compile probes: each entry names its probe in `compileProbe`; the corresponding public compile probes have goldens. The six conformances share `compile_conformances_CALayer`.
- The class is open to subclassing [initL] and inherits from `NSObject` [L]. The page writes it
  `class CALayer`, and the entry keeps that form.
- `render(in:)` takes a `CGContext` and returns `Void`, as documented at
  https://developer.apple.com/documentation/quartzcore/calayer/render(in:).
  The oracle's `compile_CALayer_render_in` records `compiled: true` for that signature.
  The solid-color rendering subset is specified in [LayerRender](LayerRender.md).

## Documented behavior

Object
- `init()` is the designated initializer of a layer outside the presentation tree [init].
- The layer an app makes is a model object: it holds the last value set, whatever is animating [Gbasic].
  Setting most of these properties starts an implicit animation in the presentation tree only [Ganim].

Defaults

| Property | Type | Default | Page |
|---|---|---|---|
| `bounds` | `CGRect` | empty rectangle, width and height 0 | [bounds], [Gtree] |
| `position` | `CGPoint` | (0, 0) | [pos], [Gtree] |
| `anchorPoint` | `CGPoint` | (0.5, 0.5) | [anchor] |
| `anchorPointZ` | `CGFloat` | 0 | [anchorZ] |
| `zPosition` | `CGFloat` | 0 | [z] |
| `transform` | `CATransform3D` | identity | [tf] |
| `sublayerTransform` | `CATransform3D` | identity | [subtf] |
| `sublayers` | `[CALayer]?` | nil | [subs] |
| `isHidden` | `Bool` | false | [hidden] |
| `opacity` | `Float` | 1 | [opacity] |
| `backgroundColor` | `CGColor?` | nil | [bg] |
| `cornerRadius` | `CGFloat` | 0 | [radius] |
| `masksToBounds` | `Bool` | false | [masks] |
| `borderWidth` | `CGFloat` | 0 | [bw] |
| `borderColor` | `CGColor?` | opaque black | [bc] |

Geometry
- `bounds` is the layer's rectangle in its own coordinates, in points [bounds].
- `position` is where the anchor point lies, in the superlayer's coordinates [pos].
- `anchorPoint` is in unit coordinates of `bounds`; (0, 0) is the top left corner on iOS and (1, 1) the
  opposite one [anchor], [Gbasic]. Transforms act about it [anchor], [tf]. Moving it without
  moving the layer needs another `position` [Gbasic].
- `anchorPointZ` is a distance in points along the z axis, not a unit coordinate [anchorZ].
- `zPosition` orders layers front to back, higher nearer the viewer. Its range is that of finite
  single-precision numbers [z]. It ranks above the order in `sublayers` when drawing [Gtree].
- `frame` is computed, in the superlayer's coordinates, from `bounds`, `anchorPoint` and `position`.
  Setting it changes `position` and `bounds` to give the rectangle [frame].
- `frame` must not be set while `transform` holds a rotation by anything but a multiple of 90 degrees [frame].
- `transform` applies to the layer and its sublayers; `sublayerTransform` only to the sublayers, typically
  for perspective [Gbasic], [subtf].
- `affineTransform()` is the affine form of `transform`; `setAffineTransform(_:)` sets `transform` from
  one [aff]. For a matrix with no exact affine form the function that converts it promises nothing [T3A].

Tree
- `superlayer` is read-only [super].
- `sublayers` is in back to front order. A layer in an array given to the setter must have no
  superlayer yet [subs].
- `addSublayer(_:)` appends, and makes the array when it was nil [add].
- `insertSublayer(_:at:)` takes a valid 0-based index [insAt].
- `insertSublayer(_:below:)` puts the layer just before the sibling in the array,
  `insertSublayer(_:above:)` just after it. Both raise an exception when the sibling is not a sublayer
  of the receiver [insRel]. The sibling is optional in the declaration; nil is not explained.
- `removeFromSuperlayer()` takes the layer, with its own sublayers, out of its superlayer's list and
  sets its `superlayer` to nil [remove].
- `replaceSublayer(_:with:)` exchanges one for another; with an old layer that is not a sublayer the
  behavior is undefined [replace].
- The guide says that an inserted layer that belongs to another hierarchy leaves it first. It says so beside
  the replacement method [Gtree].

Appearance
- `opacity` lies in 0 to 1 and values outside are clamped [opacity]. The page does not say whether the
  getter shows the clamped value.
- `backgroundColor` and `borderColor` are retained, not copied [bg], [bc].
- `cornerRadius` above 0 rounds the background and the border, and clips the contents only with
  `masksToBounds` [radius]. `masksToBounds` clips to the bounds with the corner radius [masks].
- The border is drawn inside the bounds, above contents and sublayers [bw].

Conversion
- The two layers must share an ancestor [convP], [convR].
- The pages' example has two layers with frame (0, 0, 640, 480), the second then scaled by 0.5 about its
  center. Point (50, 50) of the first is (-220, -140) in the second; rectangle (50, 50, 200, 200) is
  (-220, -140, 400, 400). The example never gives the two a common superlayer.
- With nil for the other layer, `from:` subtracts the origin of the receiver's frame and `to:` adds it.
  The pages say nothing of transforms, of a bounds origin, or of a superlayer in that case.

## Oracle answers

Probe names below are relative to `conformance/goldens/QuartzCore/CALayer/`.
Families named with a common prefix refer to the public point and rectangle probes
in both directions. Numbers in parentheses are the original questions.

### Declarations and geometry storage

- U1. Both reflected and Objective-C names are `CALayer` (`class_names`).
  The supplemental `class_objc_name` probe records the Objective-C name
  independently for judgment despite the target's reflected-name gap. Its
  golden records `CALayer`.
- U2. The individual `*_default` goldens confirm the table, with frame (0, 0, 0, 0)
  and nil superlayer. `borderColor_default_components` gives sRGB
  (`kCGColorSpaceSRGB`), four components (0, 0, 0, 1), and equality between new layers.
- U3. The precision probes for bounds, position, anchorPoint, anchorPointZ,
  zPosition, cornerRadius and borderWidth preserve Double bits at 0.1 and 1/3.
  `zPosition_range`, `zPosition_infinity` and `zPosition_signed_limits`
  establish signed saturation at 3.4028234663852886e38 for sampled out-of-range
  finite values and infinities, consistent with the documented finite range.
- U4. `bounds_negative`: (10, 20, -30, -40) becomes (-20, -20, 30, 40)
  with frame (-15, -20, 30, 40).
- U5. `bounds_position_unchanged`, `anchorPoint_position_unchanged`,
  `transform_position_unchanged` preserve position (100, 200);
  `position_bounds_unchanged` preserves bounds (5, 7, 20, 50).
- U6. `anchorPoint_outside` preserves (-1, 2).

### Frame reading

For the sampled affine transforms, the derived rule agrees with the goldens:
the anchor in layer coordinates is bounds.origin + anchorPoint * bounds.size,
with z = anchorPointZ. Subtract this anchor, apply transform, and translate
by position. The frame is the upright bounding rectangle of the transformed
bounds corners. The bounds origin cancels for frame geometry.

- U7. `frame_anchor_origin` gives identical frames for both bounds origins with
  each of the four anchors, including (-1, 2).
- U8. `frame_read_scale`, `frame_read_negative_scale`, `frame_read_translation`,
  `frame_read_rotation90`, `frame_read_rotation180`, `frame_read_rotation45`,
  `frame_read_rotation30`, `frame_read_scale_rotate`, `frame_read_rotate_scale`
  agree with transformed corner extents for both anchors. The last two
  distinguish composition order (148.564065 by 97.320508 versus
  178.564065 by 37.320508).
- U9. `frame_read_depth` gives (100, 70, 40, 40) for the y rotation with
  anchorPointZ zero, even with m34 set and zPosition 50. With anchorPointZ 20,
  the nonperspective frame is (82.679492, 70, 40, 40), and the perspective
  frame is (86.072265, 71.818182, 36.363636, 36.363636).
  `frame_projective_rotation` concatenates rotation and perspective, giving
  (115.982569, 29.537247, 42.324456, 67.283671) at all three tested z positions
  (0, 50, -40), consistent with corner-dependent homogeneous division before
  adding position. zPosition affects depth but has no effect on these frames.
- U10. `frame_parent_geometry` gives (80, 70, 80, 40) after changing each
  of the parent's sublayerTransform, transform and bounds origin.
  `frame_parent_perspective` likewise gives (105, 35, 100, 60) at every depth.
- U11. `frame_read_zero_x` gives a zero-width frame, height 80;
  `frame_read_zero_both` gives (120, 90, 0, 0) for either anchor.

### Frame setting

The sampled affine setters preserve bounds.origin. Their sizes are consistent
with applying the inverse linear transform to the requested size vector and
taking absolute component magnitudes. Their positions are consistent with
the standardized requested origin plus anchorPoint times the requested size
(componentwise), minus the transform's translation. The setter does not
generally align the transformed bounds with the requested frame: even a
90-degree rotation with an off-center anchor can give a different origin.
The singular case in U16 is consistent with using the forward linear part
when inversion fails.

- U12. `frame_set_anchor` preserves origin (15, -25), sets size (120, 70)
  and positions the anchor so each reads back (100, 130, 120, 70).
- U13. `frame_set_scale` and `frame_set_negative_scale` set size (60, 140),
  `frame_set_rotation90` sets (70, 120), and `frame_set_translation` sets
  (120, 70) and position (130, 185). All four center-anchor cases read
  back the requested rectangle. With anchor (0.25, 0.75),
  `frame_set_offset_anchor_rotation90` instead stores bounds
  (15, -25, 70, 120), position (130, 182.5), and frame (100, 165, 120, 70)
  for the requested frame (100, 130, 120, 70).
  `frame_set_offset_anchor_scale_translation` stores bounds
  (15, -25, 60, 140) and position (100, 202.5) for that same request,
  accounting for translation (30, -20), and reads back the requested frame.
- U14. Despite the documentation's restriction on setting rotated frames,
  `frame_set_rotation30` records size (138.923048, 0.621778), frame
  (99.689111, 130, 120.621778, 70); `frame_set_rotation45` records size
  (134.350288, 35.355339), frame (100, 105, 120, 120). Both positions are
  (160, 165) and all recorded components are finite.
  `frame_set_offset_anchor_rotation30` gives the same bounds size as the
  center-anchor 30-degree case, position (130, 182.5), and frame
  (99.844555, 164.730762, 120.621778, 70), consistent with the position
  rule above.
- U15. `frame_set_negative` standardizes the requested rectangle to
  (60, 40, 40, 60), retains bounds origin and sets position (80, 70).
- U16. `frame_set_zero_x` with scale (0, 2) stores finite size (0, 140),
  position (160, 165), and reads back (160, 25, 0, 280). This is consistent
  with using the original linear matrix when inversion fails.
- U17. `frame_set_order`: changing the anchor after setting the frame
  yields (120, 130, 40, 60); changing it beforehand yields (100, 100, 40, 60).
  Adding the layer before or after setting the frame yields the latter rectangle.

### Affine transforms

- U18. `setAffineTransform_matrix` gives the matrix rows (2,3,0,0),
  (4,5,0,0), (0,0,1,0), (6,7,0,1) and reads back (2,3,4,5,6,7).
- U19. `affineTransform_depth` returns affine identity in all three
  sampled non-affine cases (y rotation, z translation, perspective).
  `sublayerTransform_storage` stores translation (12,24,36) separately
  from the layer's own identity transform.

### Tree

Orders below use the letters A, B, C, D for probe indices 0, 1, 2, 3.

- U20. `removeFromSuperlayer_last`, `sublayers_set_empty` and
  `sublayers_set_nil` return nil and detach the old children.
- U21. `addSublayer_order` appends; `insertSublayer_at_0`,
  `insertSublayer_at_1`, `insertSublayer_at_3` insert at the specified
  indices. `insertSublayer_above_a/b/c` and
  `insertSublayer_below_a/b/c` place D immediately after or before the sibling.
- U22. `insertSublayer_at_10` and `insertSublayer_at_4294967295`
  append D to A, B, C and set its parent. Neither terminates the process.
- U23. `insertSublayer_below_nil` prepends D; `insertSublayer_above_nil`
  appends it.
- U24. `addSublayer_repeat` moves A to the end (B,C,A).
  `insertSublayer_existing_0` moves C to the front (C,A,B,D);
  `insertSublayer_existing_2` moves A to yield B,A,C,D,
  consistent with counting the insertion index before removal.
- U25. `insertSublayer_above_existing_a/b/c` give B,C,A; A,B,C;
  A,C,B respectively. `insertSublayer_below_existing_a/b/c` give
  B,A,C; A,B,C; C,A,B. Inserting relative to itself preserves order.
- U26. `reparent_add`, `reparent_insert`, `reparent_replace`
  give A,B,C,D; A,D,B,C; A,D,C respectively, empty the old parent
  and report the new parent link.
- U27. `replaceSublayer_new` yields A,D,C with B detached.
  `replaceSublayer_earlier` replaces C with A to give B,A;
  `replaceSublayer_later` replaces A with C to give C,B.
  Both detach the old child. `replaceSublayer_same` leaves A,B,C
  and the parent link intact.
- U28. The missing-old-child call terminated the process (see Ended the
  process); `replaceSublayer_missing_boundary` confirms a valid replacement
  and detachment.
- U29. `sublayers_set_shared` gives B,D and detaches A,C;
  `sublayers_set_reordered` gives C,A,B; `sublayers_set_duplicate`
  keeps A,A,B, with both A and B linked. `reparent_setter` gives D and
  empties its former parent, despite the documented setter restriction.
  `sublayers_remove_duplicate` removes A from A,A,B to leave A,B in the
  list, but A.superlayer is nil and B remains linked.
- U30. `removeFromSuperlayer_twice` leaves A,C and B detached.
  `removeFromSuperlayer_subtree` also preserves the removed layer's child link.
- U31. `sublayers_lifetime` and `superlayer_lifetime` observe survival
  after the initial autorelease pool drain. `sublayers_lifetime_flushed`
  observes an attached child alive and linked after CATransaction.flush(),
  and the weak child nil immediately after removal and after a second flush,
  with the parent empty (both removed records are true).
  Its standalone weak control is dead before and after flush.
  `superlayer_lifetime_flushed` observes the parent alive and linked before
  flush but dead and unlinked afterwards. These results support parent ownership
  of attached children and no lasting child ownership of the parent. The
  earlier unflushed survival does not identify the remaining holder.
  `sublayers_lifetime_repeated_commits` also records the attached child
  alive after a flush and the weak child nil immediately after removal
  and after the next flush. The child and standalone control remain
  released and the parent empty after each of three subsequent commits
  and flushes in separate autorelease pools.
- U32. `sublayers_identity_snapshot` confirms identity of the child,
  subclass and parent, and a saved array of count 1 when the current count is 2.

### Appearance

- U33. `opacity_range` keeps -0.5 and 1.5 in the model getter despite
  the documentation's clamping statement, and records 0.1 for the third
  assignment. `cornerRadius_range` and `borderWidth_range` keep -3,
  100 and 0.1. Rendering of out-of-range values is outside this area.
- U34. `backgroundColor_storage` and `borderColor_storage` preserve
  object identity and the sRGB and generic gray spaces and components,
  including sRGB alpha 0.5. Both store nil when assigned nil.
- U35. `isHidden_parent_child`, `masksToBounds_parent_child` and
  `opacity_parent_child` leave the child at its default; the independent
  toggle probes also preserve a child's true setting when the parent is
  switched off. The color, border width and corner radius parent-child
  goldens likewise preserve child defaults.

### Conversion

The affine observations support composing the layer-to-parent maps and
inverting the destination map, then bounding the four mapped corners for
rectangles. The parent sublayerTransform acts about the parent's own anchor
and cancels between siblings sharing that map. For nil and unrelated roots,
the observations support a common space outside the root, including the
root's own map. Depth and singular cases require further qualifications.

- U36. `convert_documented_attached_*` and `convert_documented_detached_*`
  both reproduce (-220, -140) and (-220, -140, 400, 400) in the scaled
  destination and (185, 145) and (185, 145, 100, 100) in the reverse direction.
  The detached case contradicts the documented common-ancestor requirement.
- U37. `convert_hierarchy_*` records both directions for siblings,
  child/parent and grandchild/grandparent. For the first pair, point
  to/from = (65,-35)/(-45,65), and rect sizes remain (35,20).
- U38. `convert_scaled_*`, `convert_rotation2_*`, `convert_rotation6_*`
  produce scaled and rotated points and upright corner extents, including
  indirect transforms; e.g. rotation6 rect-to gives
  (88.169873,-28.791651,40.310889,34.820508) on the first pair and
  (72.5,-26.291651,90.621778,86.961524) on the second.
- U39. `convert_parent_map_center_*` and `convert_parent_map_zero_*`
  distinguish the anchor pivot: child-to-root point is (-95,-185)
  at center anchor, (155,115) at zero anchor. The sibling result is
  (65,-35) in both. Their rectangle sizes likewise scale only when crossing
  the parent map.
- U40. `convert_nil_point_to` gives (45,90), (115,162.5), (155,182.5)
  for root, child, grandchild; `convert_nil_point_from` gives (-25,-60),
  (-42.5,-280), (-62.5,-320). The corresponding rectangle goldens retain
  root size (35,20), scale to (70,10) on the outward child/grandchild maps
  and (17.5,40) on inward maps. This includes the root's bounds origin and
  child transform and contradicts a general frame-origin-only rule.
- U41. `convert_self_unrelated_*` preserves input for self and translates
  across unrelated roots: to (240,70), from (-220,-40), for point (10,15).
  Rectangle size remains (35,20).
- U42. `convert_depth_*` records different projected scales in the two
  directions (rect-to width 15.909091 and rect-from width 77).
  `convert_projective_rotation_*` shows corner-dependent projective
  conversion, unchanged at depths 0, 50, -40, e.g. child-to-parent point
  (119.051864,63.577795) and reverse (-72.668673,-18.409775).
  `convert_parent_perspective_*` instead varies with child depth:
  the first child-to-parent point is (110,65), (93.333333,46.666667),
  (118.333333,74.166667), and corresponding reverse points are
  (-70,-55), (-35,-26.25), (-98,-78). These results establish depth effects
  in the parent map. In `convert_successive_tilts_point_from`,
  `convert_successive_tilts_point_to`, `convert_successive_tilts_rect_from`
  and `convert_successive_tilts_rect_to`, a child has an x rotation and
  zPosition 30, its parent has a y rotation and zPosition 40, and the root
  has sublayer perspective m34 = -1/300. In each recorded pair, direct
  child/root conversion equals conversion in two steps through the
  intermediate layer, for both points and rectangles in both directions.
  For example, the first point-to pair is (190.461538,97.769231) outward
  and (-95.641965,-23.69936) inward; the first rectangle-to pair is
  (190.461538,97.769231,52.12191,41.884159) outward and
  (-95.641965,-38.387223,31.375962,38.697965) inward. This supports
  composing the per-layer projected maps, with intermediate coordinates
  flattened to the layer plane, for the sampled configuration.
- U43. `convert_singular_*` returns finite points (70,-100) and (90,170)
  and rectangles of size (0,40) in both sampled directions, despite the
  destination's noninvertible scale. A general inverse-only rule is
  insufficient. In `convert_singular_point_to`, B to A returns (90,170),
  the point obtained by B's forward map followed by A's forward map;
  A to B returns (70,-100), obtained by A's forward map followed by
  B's inverse map. The supplemental `convert_singular_shear_*` and
  `convert_singular_translation_*` probes combine A's zero scale
  with shear or translation and use a nonsingular scale on B.
  All components of the sampled points and rectangles are finite.
  At input (20,10), B to A returns (142.5,190) with shear and (125,165)
  with translation, both equal to B's forward map followed by A's
  forward map. A to B returns (97.5,-260) and (167.5,-310),
  respectively, consistent with A's forward map followed by B's inverse.
  The corresponding rectangle goldens record extents (26.25,35) and
  (0,35) into A, and (26.25,140) and (0,140) into B, for the first
  rectangle. These observations support the per-layer fallback to the
  forward map of a singular destination layer.
- U44. `convert_rect_negative` standardizes to (-20,-20,30,40) under
  identity and translates to (20,10,30,40). `convert_rect_empty` keeps
  zero size and translates origin (10,20) to (50,50). `convert_rect_null`
  and `convert_rect_infinite` preserve the sentinel components under
  both identity and translation.

### Boundary and nonfinite inputs

- U45. Both `insertSublayer_above_unrelated` and
  `insertSublayer_below_unrelated` append D (A,B,C,D), contradicting
  the documented exception for an unrelated sibling.
- U46. Self insertion and cycle creation terminated the process (see Ended
  the process). `addSublayer_self_boundary` records initially nil parent
  and children and successful insertion of a distinct child.
  `addSublayer_cycle_boundary` confirms the three acyclic links.
- U47. `position_infinity`, `bounds_infinity`, `frame_infinity`
  preserve the sampled positive infinity components. The sampled NaN
  assignments terminated the process; `position_nan_boundary`,
  `bounds_nan_boundary`, `frame_nan_boundary` record the initial zero
  values and successful homologous assignments with zero instead.
  `anchorPoint_nan` and `anchorPoint_infinity` preserve the respective
  value in x. `transform_nan` and `transform_infinity` preserve the
  sampled matrix component. `zPosition_nan` stores NaN, while
  `zPosition_infinity` and `zPosition_signed_limits` saturate as in U3.

## Notes for the probes

- Read the layer that was changed, never `presentation()`. No run loop turn is needed for model values. A
  probe that wants no implicit animation makes layers without a delegate and outside any window.
- Subclass only to tell objects apart. Otherwise record an order through a dictionary from object
  identity to a letter; `name` has no entry in this area.
- `CATransform3D` is not a type ProbeKit records: write its sixteen fields as an array of `Double`, in the
  order m11, m12, ..., m44.

## Probe coverage

The compile probes reference the declared types and members, including the shared
conformance constraints. Public model-value probes cover U1–U47, with isolated
calls for invalid tree operations and nonfinite inputs. The singular conversion
and frame cases record finiteness separately from the geometry. Precision probes
record the bit patterns of the stored values.

The public goldens include the supplemental lifetime, projective conversion,
frame and signed-limit probes. The public probe results are recorded above.

### Additional projective boundary observations

- U9/U10: `frame_eye_depth` reads the child frame with parent sublayer
  perspective m34 = -1/200 at zPosition 199, 200, 201 and 250. The depths
  distinguish a positive, zero and negative homogeneous divisor in the
  parent's map. `frame_projective_cross` instead changes the child's own
  transform, first with m14 = -1/200 and then with a negative y rotation
  of pi/3 concatenated with perspective m34 = -1/200. Bounds widths 199,
  200 and 400 test corners before, at and across the direct matrix's pole,
  as well as corners on opposite sides of the tilted layer's pole.
  `frame_eye_depth` records (0, 0, 400, 80) at every depth. In
  `frame_projective_cross`, width 199 with the direct matrix gives
  (0, 0, 39800, 16000). Widths 200 and 400 give CGRect.infinite's
  finite sentinel components. The tilted matrix gives finite ordinary
  rectangles at widths 199 and 200 and the infinite sentinel at 400.
- U42: `convert_eye_depth_*` uses the same depths, converting points and
  rectangles between parent and child in both directions with both
  overloads. `convert_projective_cross_*` uses the direct and tilted
  matrices with points near and beyond the poles, and rectangles with
  corners at or on opposite sides of the poles. The negative x inputs
  also test the inverse of the direct map, whose pole is at x = -200.
  These observations distinguish ordinary homogeneous division from
  clipping or a finite fallback, and distinguish corner-wise projection
  from special handling of rectangles that straddle the eye plane.
  `convert_eye_depth_point_to` records (4000, 3000) outward and
  (0.1, 0.075) inward at depth 199 for (20, 15). At depth 200 the
  outward point has positive infinity in both components and the inward
  point has two NaNs. Depths 201 and 250 yield positive infinity in both
  directions for this point. The zero point gives NaNs at all three
  depths. `convert_eye_depth_rect_to` records the infinite rectangle
  sentinel in both directions at depths 200 and beyond.
  In `convert_projective_cross_point_to`, the direct matrix gives
  (39800, 3000) for (199, 15), positive infinities for (200, 15)
  and points beyond the pole, and negative/positive infinity for the
  sampled inverse points at and beyond its pole. These results support
  dividing by the homogeneous divisor clamped to zero from below.
  `convert_projective_cross_rect_to` records the infinite rectangle
  sentinel when the sampled rectangles reach or cross the eye plane.
- U43: `convert_edge_on_*` uses x and y rotations at pi/2 and pi/2 plus
  or minus 0.000001 radians. The projected linear determinant is very
  small at pi/2. Both point and rectangle conversions run in both
  directions with both overloads, distinguishing inversion of an almost
  singular map from a fallback to the forward map.
  `convert_edge_on_point_to` records very large but finite inverse
  coordinates on either side of pi/2 (about ±65 million in y for the
  x rotation), while the exact edge-on inverse produces NaN and signed
  infinity or two NaNs. `convert_edge_on_rect_to` records the infinite
  rectangle sentinel for the inverse at pi/2 and finite rectangles on
  either side. This distinguishes a singular projection of an invertible
  spatial rotation from the singular affine map in U43.

Each new geometry record includes the classification of every component
(finite, NaN, positive infinity or negative infinity) and the numeric
components with a zero placeholder for each nonfinite component. The
public oracle goldens record the classifications and values described above.

The supplemental `convert_singular_perspective_*` public probes extend U43
to an exactly zero x scale combined with m34 = -1/200. They concatenate
the perspective directly after scale (0, 2, 1), after a subsequent z
translation of 50, and after a subsequent x rotation of pi/6. The three
matrices distinguish an unchanged homogeneous divisor on the layer plane,
a constant changed divisor, and a divisor varying with the input y
coordinate. Points and rectangles are converted between the singular layer
and its parent, and between the singular layer and a translated, scaled
sibling. Both overloads record both directions, with classifications and
finite numeric components as above. `convert_singular_perspective_point_to`
records all finite coordinates. For input (20, 15), outward conversion
to the parent gives (130, 110), (130, 120), and (130, 108.087310) for the
three matrices respectively. Inward conversion gives (130, 110),
(130, 110), and (130, 114.641016). The corresponding sibling-to-child
results are (130, 355), (130, 355), and (130, 397.542648).
`convert_singular_perspective_rect_to` records zero width in both directions,
with inward parent-to-child heights 40, 40, and 46.188022 for the first
rectangle. The tilted fallback's y coefficient is 2/cos(pi/6), consistent
with using the forward spatial matrix for the inverse conversion and
intersecting the transformed ray with the destination's plane before
dividing by its homogeneous coordinate. With the translated matrix this
intersection cancels the z translation. An invertible spatial transform
whose projection is singular still follows the edge-on behavior above.

The supplemental `convert_singular_z_scale_*` probes compare scale
(2, 3, 1) with scale (2, 3, 0). Both have the same invertible
layer-plane projection, while the latter spatial matrix is singular.
They convert points and rectangles between the child and its parent,
and between the child and a translated, scaled sibling. Both overloads
record both directions, including component classifications. The inward
results distinguish division by the x and y scale factors from use of
the forward spatial matrix when its determinant is zero.
`convert_singular_z_scale_point_to` records identical outward coordinates
for both scales (for example (170, 125) into the parent for (20, 15)).
The corresponding inward point is (-55, -21.666667) for z scale 1 and
has two NaN components for z scale 0. All sampled inward points into
the zero-z-scale layer have two NaNs, including conversion from the sibling.
`convert_singular_z_scale_rect_to` records identical outward rectangles
and the infinite rectangle sentinel in every inward zero-z-scale case.
These observations establish that the singular spatial fallback applies
even when the layer-plane projection is invertible. In the ray-intersection
rule above, the zero z coefficient gives an indeterminate intersection
for the sampled matrices.

The supplemental `convert_edge_on_own_perspective_*` and
`convert_edge_on_parent_perspective_*` public probes extend U42/U43 to
x and y rotations of plus and minus pi/2 combined with m34 = -1/200.
The parent has bounds (0, 0, 300, 200) and a central anchor, so its
perspective pivot is (150, 100). The child has bounds (0, 0, 100, 80)
and a central anchor. With perspective in the child's own transform,
the probes apply the rotation about the child's anchor, followed by
either zero translation or translation (45, -35, 0), then perspective.
The translation places the rotated plane off the local perspective
pivot while the child's position remains (150, 100). With perspective
in the parent's sublayerTransform, the child instead has only the
rotation in its own transform and position (150, 100) or (195, 65).
Each configuration records points and rectangles in both directions
using both overloads. Inputs include the child center, parent pivot,
offset position and off-center samples. The component classifications
and finite numeric components distinguish ray/plane degeneracy when
the rotated plane contains the eye from the offset-plane intersection.
The first inward point in each of the four point goldens has negative
infinity in both coordinates. The corresponding first inward rectangle in
each of the four rectangle goldens has the infinite rectangle sentinel's
components. For the negative y rotation with the offset, inward conversion
of (150, 100) records (-4.932073513889657e17, 78.850103) in both
`convert_edge_on_own_perspective_point_to` and
`convert_edge_on_parent_perspective_point_to`. The zero-offset results
include two NaNs and signed infinities. These observations are consistent
with inverting the spatial matrix first, then solving for the incoming ray's
z coordinate where its transformed z is zero, and using a fused multiply-add
of that coordinate and the spatial inverse's third-row coefficient into
each of the other homogeneous coordinates. The divisor is clamped to zero
as in U42. The fused accumulation preserves the small nonzero divisor in
the offset example. The purely non-perspective edge-on cases in U43 still
use the projected linear solve.

The supplemental `convert_zero_y_z_own_perspective_*` and
`convert_zero_y_z_parent_perspective_*` public probes extend U43 to scales
(2, 0, 1) and (2, 3, 0). Each scale is concatenated with perspective
m34 = -1/200, either directly or after a rotation of pi/6 about (1, 2, 3),
a depth translation of 50, or both in that order. The resulting matrix is
assigned to the child's transform or the parent's sublayerTransform. Both
point and rectangle overloads of `convert`, with `to` and `from`, record
each component's classification and finite value in both directions between
the child and parent and between the child and a scaled sibling.
`convert_zero_y_z_own_perspective_point_to` records inward and outward
(170, 80) for (20, 15) with the direct zero y scale. Adding the mixed-axis
rotation gives outward (163.428892, 96.036151) and inward
(167.989898, 96.037467). Adding both rotation and depth translation gives
outward (173.905404, 101.061831) and inward (152.447731, 100.039609).
`convert_zero_y_z_parent_perspective_point_to` records (50, 150) in both
directions with the direct zero y scale and, with both rotation and
translation, outward (-92.398720, -14.251857) and inward
(44.508345, 73.814805). These results are consistent with the forward
spatial fallback applied to each composed parent map, including the
ray intersection and pivot translations described above.
For the zero z scale, the same point probes give two NaNs in the inward
parent-to-child direction for all four suffixes and finite outward points
for (20, 15). The corresponding `convert_zero_y_z_own_perspective_rect_to`
and `convert_zero_y_z_parent_perspective_rect_to` goldens record the infinite
rectangle sentinel inward for all four suffixes with the input rectangle
(20, 15, 35, 20). With zero y scale and the mixed-axis rotation, the same
rectangle goldens record finite inward size (66.482321, 28.065568),
including after the depth translation. The existing spatial inverse fallback
and ray intersection reproduce all eight supplemental probes.

## Not probed

- Temporary retention of a detached child or a parent before the implicit
  transaction commits awaits the transaction area. The existing lifetime
  probes observe survival but do not identify the owner or the ordering of
  implicit commit relative to run-loop activity. Probe the weak references
  before and after a run-loop turn without an explicit flush or commit.

## Ended the process

In oracle request 001797650712010-fb874a13, these calls on a model CALayer terminated the host:

- `layer.addSublayer(layer)`, with a new detached receiver. The inserted
  layer must differ from the receiver. The boundary probe observes the
  detached receiver and then inserts a distinct new layer.
- `b.addSublayer(a)`, where `a` is the superlayer of `b`. Inserting a
  layer must not create a cycle in the tree. The boundary probe builds
  an acyclic chain and observes its links.
- `parent.replaceSublayer(d, with: b)`, where the receiver's children
  are A, B, C and D is detached. The old layer must be a child of the
  receiver. The boundary probe observes the detached candidate and
  replaces a current child instead.

The three failing calls were discarded with the conformance tool. Other
crashes in this request were caused by the recorder's handling of native
geometry and CGFloat values. The repaired probes explicitly record Double
components of the same values. The compiler also required typed nonfinite
literals and separately typed matrix arrays. Those repaired sources and the
new boundary probes have goldens, cited in U28 and U46.

Oracle request 001797651150908-37ebef9d also ended the process for these setters, each on a freshly initialized
model CALayer with zero bounds and position and identity transform:

- `bounds = CGRect(x: 5, y: 6, width: CGFloat.nan, height: 40)`.
  Bounds components must contain no NaN.
- `position = CGPoint(x: CGFloat.nan, y: 20)`.
  Position components must contain no NaN.
- `frame = CGRect(x: CGFloat.nan, y: 20, width: 40, height: 50)`.
  The derived position must contain no NaN.

The probes were discarded. The boundary goldens cited in U47 observe the state
immediately before the setters and make the same assignments with zero in place
of NaN.

Oracle request 001797674250380-03c78c7c ended the process for four `frame`
assignments on a detached model CALayer with identity transform, bounds
(5, 6, 40, 60), position (100, 120) and anchorPoint (0.25, 0.75):

- `frame = CGRect(x: 10, y: 20, width: 40, height: -CGFloat.infinity)`
  and `frame = CGRect(x: 10, y: 20, width: -CGFloat.infinity, height: 60)`
  raised CALayerInvalidGeometry for a NaN position component.
- `frame = CGRect(x: 10, y: 20, width: 40, height: CGFloat.infinity)`
  and `frame = CGRect(x: 10, y: 20, width: CGFloat.infinity, height: 60)`
  raised CALayerInvalidGeometry for a NaN bounds size component after
  setting the position.

The derived position and bounds must contain no NaN. The corresponding
`frame_size_infinity_boundary` probe records the state before assigning
and replaces each infinite dimension with a large finite value of the same
sign. Its golden records standardized bounds and finite frame and position for
all four large finite dimensions.

## Supplemental oracle answers

- `frame_set_projective_anchor_z` assigns (100, 130, 120, 70) with a y rotation
  concatenated with perspective, a noncentral anchor and anchorPointZ = 20.
  It stores bounds (15, -25, 120, 70) and position (130, 182.5), and reads
  frame (94.872686, 125.440748, 54.353036, 76.079002). The sampled setter
  uses the requested size without affine inversion for this non-affine matrix,
  consistent with using the identity returned by `affineTransform()`.
- `convert_parent_anchor_z_perspective_*` converts points and rectangles between
  a child and its grandparent through a parent with perspective sublayerTransform,
  y rotation and anchorPointZ = 30. For point (20, 5) at child z = 0, 50, -40,
  child-to-root results are respectively (216.553232, 107.391304),
  (218.784825, 84.444444), (215.363049, 119.62963). The reverse results for the
  same input are (-224.659838, -112.75), (-173.64683, -66.5),
  (-265.470245, -149.75). For rectangle (20, 5, 70, 35), the outward extents
  are respectively (56.236145, 30.434783), (71.857297, 38.888889),
  (47.904865, 25.925926); the reverse extents are (87.132572, 40.25),
  (68.190709, 31.5), (102.286063, 47.25). Both overload directions agree. These observations
  agree with subtracting the parent anchor in all three dimensions before
  applying its sublayerTransform.
- `convert_successive_z_rotations_rect_*` returns a direct rectangle size of
  (28.377183, 38.983785) versus (53.12592, 53.12592) when explicitly converted
  through the intermediate layer, in both directions. This supports mapping
  the original corners in direct conversion.
- The `opacity_nonfinite_*`, `cornerRadius_nonfinite_*` and
  `borderWidth_nonfinite_*` goldens preserve NaN and both signed infinities
  in the model getters.
- The `bounds_size_*_infinity` goldens record positive infinity for the
  assigned dimension, unchanged position (100, 120), and a derived frame
  with negative infinity as the corresponding origin and positive infinity
  as the corresponding size. For a negative infinite input dimension the
  corresponding bounds origin also becomes negative infinity. All four
  assignments and derived-frame reads return. The matching `frame` setters
  terminate the process as recorded above.
- The two `convertTime` compile probes use Double for the time argument and
  result and have fresh goldens recording compiled=true.

## UIView exceptional conversion observations

The UIView area's `convert_infinite_center` records CALayer point
conversion into a sibling with an infinite X position as negative
infinity and NaN, and out of it as two NaNs. The `convert_nan_affine`
probe records two NaNs in both directions with a NaN affine component.
Both probes record CGRect.infinite for every layer rectangle conversion.
`convert_rank_one_affine` records finite points and zero-width rectangles
in both directions for a rank-one affine transform, consistent with U43.

`convert_point_infinite_center_parent` in UIView confirms that a finite
point converted directly out of a layer with an infinite position retains
the sign and axis of the infinity and has a finite other coordinate.
Inward conversion reverses the sign and returns NaN on the other axis.
`convert_point_nonfinite_input` in UIView records two NaNs for each
non-finite point converted between finite siblings. Direct outward
conversion of a point with one signed infinity and one finite coordinate
preserves the infinity and returns NaN on the other axis. Every other
non-finite input yields two NaNs in that direct outward conversion.
