<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/LayoutConstraints

Spec memo for constraint-based layout: `NSLayoutConstraint` with its nested types, the layout anchors,
`UILayoutGuide`, `UILayoutPriority`, and what the constraint members of `UIView` do. A baseline area:
nothing under `Sources/`. Statements under "Documented behavior" are own-words summaries of the cited
pages. Oracle answers are the goldens
under `conformance/goldens/UIKit/LayoutConstraints/`, stated under "Observed", which also says where the
simulator departs from the documentation.

## Sources

Read 2026-12-23, one page at a time; reference pages in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. `U` stands for
`https://developer.apple.com/documentation/uikit`, `C` for `U/nslayoutconstraint`, `V` for `U/uiview`,
`G` for `https://developer.apple.com/library/archive/documentation/UserExperience/Conceptual/AutolayoutPG`
(the archived Auto Layout Guide).

| Tag | Page |
|---|---|
| [C] | C |
| [init] | C/init(item:attribute:relatedby:toitem:attribute:multiplier:constant:) |
| [vfl] | C/constraints(withvisualformat:options:metrics:views:) |
| [active] | C/isactive, C/activate(_:), C/deactivate(_:) |
| [data] | the pages of the properties under C (items, attributes, relation, multiplier, constant, anchors) |
| [prio] | C/priority |
| [ident] | C/identifier, C/shouldbearchived |
| [types] | C/attribute, C/relation-swift.enum, C/axis, C/formatoptions and their members |
| [anchor] | U/nslayoutanchor and its six `constraint` methods |
| [xy] | U/nslayoutxaxisanchor, U/nslayoutyaxisanchor and their methods |
| [dim] | U/nslayoutdimension and its nine methods |
| [guide] | U/uilayoutguide and its members |
| [UP] | U/uilayoutpriority and its members |
| [add] | V/addconstraint(_:), V/constraints |
| [tamic] | V/translatesautoresizingmaskintoconstraints |
| [margins] | V/layoutmargins, V/directionallayoutmargins, V/preservessuperviewlayoutmargins, V/insetslayoutmarginsfromsafearea, V/layoutmarginsguide, U/positioning-content-within-layout-margins |
| [safe] | V/safearealayoutguide, U/positioning-content-relative-to-the-safe-area |
| [intr] | V/intrinsiccontentsize, V/nointrinsicmetric, V/invalidateintrinsiccontentsize(), V/setcontenthuggingpriority(_:for:), V/setcontentcompressionresistancepriority(_:for:) |
| [fit] | the two V/systemlayoutsizefitting pages |
| [pass] | V/layoutifneeded(), V/updateconstraints(), V/setneedsupdateconstraints(), V/updateconstraintsifneeded(), V/requiresconstraintbasedlayout, V/addlayoutguide(_:), V/alignmentrectinsets |
| [anatomy] | G/AnatomyofaConstraint.html |
| [recipes] | G/ViewsWithIntrinsicContentSize.html |

## Scope

The entries of `api-docs/UIKit.json` with `"area": "UIKit/LayoutConstraints"`: `NSLayoutConstraint`,
`.Attribute`, `.Relation`, `.Axis`, `.FormatOptions`, `NSLayoutAnchor`, `NSLayoutXAxisAnchor`,
`NSLayoutYAxisAnchor`, `NSLayoutDimension`, `UILayoutGuide` and `UILayoutPriority`, whole apart from what the
gaps file names, with their listed conformances.

- The constraint members of `UIView` (`constraints`, adding and removing, the anchors, layout guides,
  margins, safe area, intrinsic size, priorities, alignment rectangle, fitting size, constraint pass)
  already have entries in the area `UIKit/UIView` with compile probes there. Their behavior is this
  memo's; they are not entered twice.
- `UIViewController` and `UIScrollView` members stay with those areas. `UIKeyboardLayoutGuide`,
  `UITrackingLayoutGuide`, `UIStackView` and `UIView.LayoutRegion` are not part of this area.
- `NSDirectionalEdgeInsets` is not transcribed by this item. Runtime probes use `layoutMargins`
  (`UIEdgeInsets`), so that they need no further type on the target.
- What is left out for want of a page is in `docs/known-gaps/UIKit/LayoutConstraints.md`.
- The class pages declare the classes `@MainActor` [C][anchor][guide]. `firstItem` and `secondItem` are
  `unowned(unsafe)`, `firstAnchor` and `secondAnchor` `@NSCopying` [data], `owningView` `weak` [guide].
- Compile probes: each entry names its probe (`compile_NSLayoutConstraint`,
  `compile_NSLayoutConstraint_enums`, `compile_NSLayoutConstraint_FormatOptions`,
  `compile_conformances`, `compile_NSLayoutAnchor`, `compile_NSLayoutXAxisAnchor`,
  `compile_NSLayoutYAxisAnchor`, `compile_NSLayoutDimension`, `compile_UILayoutGuide`,
  `compile_UILayoutPriority`): ten of the 120.

## Documented behavior

### Constraints

- A constraint is the linear relation `item1.attribute1 (=, <=, >=) multiplier × item2.attribute2 +
  constant`. It is a relation, not an assignment: the solver may move either side [C][anatomy].
- A constraint with no second item uses `nil` and `notAnAttribute` [init]. The guide writes such a
  constraint with multiplier 0 [anatomy].
- The initializer raises `NSInvalidArgumentException` for an invalid constraint; the page's examples are a
  location attribute set to a constant and a position related to a size [init].
- Not allowed [anatomy]: size related to location; a constant for a location; a multiplier other than 1
  between location attributes; vertical related to horizontal; `leading`/`trailing` related to
  `left`/`right`. The anchor page repeats the last as a crash at run time that the types do not prevent
  [anchor].
- `constant` is the only one of the equation's terms that can be changed after creation [data].
- `shouldBeArchived` is false by default [ident]. `identifier` names a constraint; names beginning with
  `NS` are reserved [ident].

### Activation

- A new constraint is inactive, and only active constraints take part in layout [active].
- Activating adds the constraint, as `addConstraint(_:)` does, to the closest common ancestor of its
  items; deactivating removes it from there. Activating a constraint whose items have no common ancestor
  raises an exception [active].
- `activate(_:)` and `deactivate(_:)` have the effect of setting `isActive` on each element [active].
- A constraint added by hand to a view may name only that view and its descendants, and is evaluated in
  that view's coordinates [add].

### Priority

- Priorities lie in (0, 1000]; 1000 is required, everything lower is optional; a constraint is required by
  default [C][prio][anatomy].
- Required constraints are solved first, then optional ones from high to low. An optional constraint that
  cannot hold is still approached as closely as possible: for `a == b` the difference is minimized
  [C][prio][anatomy].
- Changing a priority between required and optional after the constraint is installed raises an exception;
  between two optional values it is allowed [prio].
- `UILayoutPriority` is a `Float` raw value with the constants `required`, `defaultHigh`, `defaultLow`,
  `fittingSizeLevel`, `dragThatCanResizeScene`, `sceneSizeStayPut`, `dragThatCannotResizeScene` [UP]. The
  guide names low 250, medium 500, high 750, required 1000 [anatomy].

### Anchors

- Anchor objects are factories of constraints. The three subclasses restrict the argument to an anchor of
  the same kind; `NSLayoutAnchor` itself is not used directly [anchor][xy][dim].
- `constraint(equalTo:constant:)` means `self = other + c`: to the right for left/right, in reading
  direction for leading/trailing, downwards for vertical anchors, larger for dimensions. The greater and
  less forms are the same with `>=` and `<=` [anchor].
- A dimension anchor also gives `self = constant`, and `self = m × other + c` with its two other relations
  [dim].
- `constraint(...SystemSpacingAfter/Below:multiplier:)` places the receiver after or below the argument by
  `multiplier` times a system spacing that the system derives from the anchors. "After" follows the
  layout direction [xy].
- `anchorWithOffset(to:)` gives a dimension for the space from the receiver to the argument [xy].
- There are no margin anchors on a view; the margins guide's anchors serve [anchor].

### Layout guides

- A guide is a rectangle in its owning view's coordinates that takes part in layout without being a view
  [guide].
- `addLayoutGuide(_:)` appends it to `layoutGuides` and sets `owningView`; a guide has one owning view, and
  `owningView` is not to be set by hand [guide][pass].
- `identifier` is empty by default; names beginning with `NS` or `UI` are reserved, and the system may give
  its own guides such names [guide].
- `layoutFrame` is valid by the time the owning view's `layoutSubviews()` runs [guide].

### Views in layout

- `translatesAutoresizingMaskIntoConstraints` is true for a view made in code; the system then makes
  constraints that reproduce the autoresizing mask, and `frame`, `bounds`, `center` position the view. A
  view laid out by the app's constraints sets it to false [tamic].
- `layoutIfNeeded()` lays out the subtree from the receiver if a layout is pending [pass].
- `setNeedsUpdateConstraints()` makes the system call `updateConstraints()` before layout;
  `updateConstraintsIfNeeded()` brings the constraints of the subtree up to date; an override calls super
  last [pass].
- `requiresConstraintBasedLayout` is overridden to answer true by views that cannot lay out without
  constraints [pass].

### Margins and safe area

- `layoutMargins` is the spacing to the view's content; `directionalLayoutMargins` leading and trailing
  correspond to left and right by the layout direction [margins].
- `layoutMarginsGuide` stands for the margins [margins].
- `insetsLayoutMarginsFromSafeArea` is true by default: margins outside the safe area are moved into it.
  `preservesSuperviewLayoutMargins` is false by default; when true, margins grow by the smallest amount
  that keeps content inside the superview's margins [margins].
- A controller's root view has default margins that reflect system minimum margins and the safe area; the
  controller's `viewRespectsSystemMinimumLayoutMargins` turns the minimum off [margins].
- `safeAreaLayoutGuide` is the part of the view not covered by bars and other content. A view that is not
  in a hierarchy or not yet on screen has a guide equal to its own edges; so does a view wholly inside its
  superview's safe area. The root view also accounts for `additionalSafeAreaInsets` [safe].

### Intrinsic size

- `intrinsicContentSize` is the size a view wants from its content alone, independent of its frame;
  `noIntrinsicMetric` stands for no size in a dimension. A plain view has none [intr][anatomy].
- Each dimension acts as two inequalities: hugging (`size <= intrinsic`) and compression resistance
  (`size >= intrinsic`), each with its own priority; by default 250 and 750 [anatomy].
- `invalidateIntrinsicContentSize()` makes the next layout take the new size [intr].
- Two views stretched with equal hugging priority make an ambiguous layout [anatomy]; the lower hugging
  priority stretches [recipes].

### Other

- `alignmentRectInsets` is zero by default; a view that returns others is aligned by the rectangle inset
  from its frame [pass].
- `systemLayoutSizeFitting` returns the size that satisfies the constraints and is nearest the target size,
  at the given fitting priorities, without changing the view; `layoutFittingCompressedSize` and
  `layoutFittingExpandedSize` ask for the smallest and largest; `fittingSizeLevel` as a fitting priority
  asks to stay near the target [fit][UP].

## Observed

Each statement names the public golden (under `conformance/goldens/UIKit/LayoutConstraints/`) that shows
it, and holds for the recorded inputs. The numbers U1-U39 are those of the points the memo asked about.
The oracle's display scale was 3 (`three_equal_thirds`) and its screen 402 by 874
(`safe_area_of_root_and_children`).

### Where the simulator departs from the documented behavior

- A multiplier other than 1 between two location attributes is accepted and solved, for `centerX`
  (`multiplier_on_center_attribute`) and `trailing` (`multiplier_on_trailing_attribute`), against [anatomy].
- A constraint with no second item reads a multiplier of 1, also when made with 0
  (`initializer_constant_with_multiplier_zero`), against the guide's way of writing it [anatomy].
- On a root in no window, a change of constant, optional priority, active constraint, margins, content
  priority or invalidated intrinsic size does not by itself make the next `layoutIfNeeded()` move anything
  (U15).
- A margins or safe-area guide first read after a layout pass has a zero `layoutFrame` until a later pass
  (`margins_of_detached_views`, `preserved_superview_margins`,
  `detached_safe_area_guide_with_bounds_origin`).
- The safe-area guide of a detached view with bounds origin (7, -11) reads origin (0, 0), not the bounds
  [safe] (`detached_safe_area_guide_with_bounds_origin`).

### Values and new objects

- U1. `Attribute`: `notAnAttribute` 0, `left` 1, `right` 2, `top` 3, `bottom` 4, `leading` 5, `trailing` 6,
  `width` 7, `height` 8, `centerX` 9, `centerY` 10, `lastBaseline` 11, `firstBaseline` 12, `leftMargin` 13,
  `rightMargin` 14, `topMargin` 15, `bottomMargin` 16, `leadingMargin` 17, `trailingMargin` 18,
  `centerXWithinMargins` 19, `centerYWithinMargins` 20; `init?(rawValue:)` of -1, 0 and 21 is not nil
  (`attribute_raw_values`). `Relation` -1, 0, 1 (less, equal, greater) and `Axis` 0, 1 (horizontal,
  vertical); no `init?(rawValue:)` from -2 to 2 (`Relation`) or -1 to 2 (`Axis`) is nil
  (`relation_and_axis_raw_values`).
- U1. `FormatOptions`: `alignAllLeft` 2, `Right` 4, `Top` 8, `Bottom` 16, `Leading` 32, `Trailing` 64,
  `CenterX` 512, `CenterY` 1024, `LastBaseline` 2048, `FirstBaseline` 4096, `alignmentMask` 65535,
  `directionLeadingToTrailing` 0, `directionLeftToRight` 65536, `directionRightToLeft` 131072,
  `directionMask` 196608, `spacingBaselineToBaseline` and `spacingMask` 524288
  (`format_options_raw_values`).
- U1. `UILayoutPriority`: `required` 1000, `defaultHigh` 750, `dragThatCanResizeScene` 510,
  `sceneSizeStayPut` 500, `dragThatCannotResizeScene` 490, `defaultLow` 250, `fittingSizeLevel` 50
  (`priority_constants`).
- U2. Both initializers keep 0, -1, 1001 and 999.5 as given; `<` and `==` follow the raw value, and equal
  values are one element of a `Set` (`priority_construction_and_order`).
- U3. A constraint from the initializer is inactive, priority 1000, `identifier` nil, `shouldBeArchived`
  false; items, attributes, relation, multiplier and constant read as passed (but see the multiplier
  above). `firstAnchor` and `secondAnchor` are both `==` and `===` to the view's anchor
  (`initializer_between_two_views`); with no second item `secondAnchor` is nil
  (`initializer_constant_with_multiplier_one`, `..._zero`).
- `identifier`, `shouldBeArchived`, `constant` (a negative fraction) and `priority` of an inactive
  constraint read back as set; priority goes from 321 to required, and `identifier` back to nil
  (`constraint_mutable_properties`).
- U4. An anchor constraint is inactive, priority 1000, with the receiver as first and the argument as second
  item and attribute, the relation of the method, the given constant (0 if none) and multiplier (1 if none)
  (`x_anchor_constraint_family`, `y_anchor_constraint_family`, `dimension_pair_family`). The constant forms
  of a dimension have a nil second item and anchor, `notAnAttribute` and multiplier 1
  (`dimension_constant_family`). The view anchors report the view and the attribute of their name
  (`view_anchor_items_and_attributes`).
- U5. An anchor of a guide reports the guide as the item and the plain attribute: the margins guide's left
  is `.left` of the guide, not `.leftMargin` of the view (`guide_anchor_items`).
- U6. Two reads of one anchor of a view are identical, equal and of equal hash; `leftAnchor` is not equal to
  `leadingAnchor`, nor one view's anchor to another's (`anchor_object_identity`). Two equal
  `constraint(equalTo:)` calls give two unequal objects (`repeated_factory_calls`).
- U7. `anchorWithOffset(to:)` is the signed distance from receiver to argument: 40 and 50 forward, -40
  reversed (multiplied by -1 it gives width 40). A constraint of `c.width` to such a dimension reports first
  `c`/`width`, a nil second item, `notAnAttribute`, multiplier 1, constant 0 (`offset_dimension_forward`).
  `constraint(equalToConstant:)` on the offset dimension reports a nil first item and `notAnAttribute`
  (`offset_dimension_reversed`). A constraint on an offset dimension is held by the closest common
  ancestor of all the views involved, those of both its anchors included: the parent of the two views for a
  constant, the root when a view outside that parent is related to it (`offset_dimension_forward`).

### Activation and holding view

- U8. The closest common ancestor holds the constraint: the parent for siblings and for a child and parent in
  either order (`holder_siblings_and_parent`); the shared ancestor for cousins and for unequal depths
  (`holder_cousins`); the view itself for its width, aspect ratio and the root's own height
  (`holder_single_view_constraints`). A guide counts as its owning view (`holder_guides`).
- U9. `constraints` is in order of activation, `activate(_:)` in array order
  (`constraints_order_after_activation`). Activating again, or listing one twice, leaves one occurrence;
  deactivating an inactive one and activating or deactivating an empty array do nothing
  (`activation_repeated`).
- U10. `addConstraint(_:)` and `addConstraints(_:)` set `isActive`, and the removing methods clear it
  (`add_constraint_on_closest_ancestor`). Added to a higher ancestor, it stays there, also after
  `isActive = true`; `isActive = false` removes it (`add_constraint_on_higher_ancestor`).
  `removeConstraint(_:)` on a view that does not hold it changes nothing
  (`remove_constraint_from_other_view`).
- U11. `removeFromSuperview()` deactivates the constraints from the removed view to its parent and sibling;
  its own width and the sibling's constraint to the parent stay, and adding it back restores nothing
  (`removal_from_superview`). Moving to another parent deactivates the one to the old parent; the one to the
  still-common root and the own height stay (`moving_to_another_parent`). A removed subtree keeps its
  internal constraints and loses those to views outside (`removing_a_subtree`).
- U12. `removeLayoutGuide(_:)` deactivates every constraint on the guide and clears `owningView`
  (`removing_a_layout_guide`). Adding an owned guide to another view moves it (`moving_a_layout_guide`).
  `layoutGuides` is in order of adding. A new guide has identifier `""` and no owner. Reading
  `safeAreaLayoutGuide` and then `layoutMarginsGuide` raises the count from 2 to 3 to 4; they are named
  `UIViewSafeAreaLayoutGuide` and `UIViewLayoutMarginsGuide`, are owned by the view, and each read gives the
  same object (`layout_guides_order_and_system_guides`).
- U13. Frame-positioned views list no autoresizing constraints before or after layout
  (`autoresizing_entries_in_constraints`). `translatesAutoresizingMaskIntoConstraints` defaults to true,
  with and without a frame; `UIView.requiresConstraintBasedLayout` is false
  (`translates_and_requires_defaults`).
- A view of intrinsic size (70, 35), pinned at leading and top, lists no constraints before layout and 2 in
  its own `constraints` after it: `width` = 70 and `height` = 35, each with itself as first item, no second
  item, multiplier 1 and priority 1000. With `noIntrinsicMetric` as width it lists only `height` = 25; a
  plain view lists none (`intrinsic_size_with_corner_pins`). The priorities read there are not those at
  which the intrinsic size acts (U34).

### When frames change

- U14. Activation leaves the frame zero; `layoutIfNeeded()` on the root solves it, in no window
  (`frames_before_and_after_layout`) and in one (`layout_in_a_window`). `layoutIfNeeded()` on the
  constrained leaf alone gave frame (-15, -20, 30, 40) for a pin of (10, 20, 30, 40)
  (`layout_of_the_leaf_only`).
- U15. In no window, the frame is unchanged right after the change and after `layoutIfNeeded()`, and changes
  after `setNeedsLayout()` and `layoutIfNeeded()`. In a window it is unchanged right after the change and
  changes at `layoutIfNeeded()` (`constant_change_timing`, `optional_priority_change`,
  `replacing_a_constraint`, `margin_change_moves_pinned_view`, `invalidated_intrinsic_size`,
  `content_priority_change_after_layout`). `layoutSubviews()` of the holding view runs once after a changed
  constant or a swapped constraint in a window and not in no window; setting the same constant runs it in
  neither (`layout_subviews_counts_after_changes`).
- U16. Writing a detached root's `frame` leaves the subview until `layoutIfNeeded()`, which solves for the
  new size (`superview_resize`). A frame-positioned sibling takes part by its frame, and writing that frame
  moves the constrained view at the next `layoutIfNeeded()` (`constraint_to_frame_positioned_sibling`). A
  frame written to a constrained view reads back until `layoutIfNeeded()`, which restores the solution with
  no `setNeedsLayout()` (`frame_written_to_constrained_view`).
- U17. Under a scale of (2, 3) the constraints set `bounds` and `center` as without it, and `frame` is the
  transformed rectangle (`transformed_constrained_view`).
- U18. A guide constrained before the first layout reads zero before it and its solution inside
  `layoutSubviews()` and after (`guide_layout_frame_timing`).

### Solutions

- U19. Each pair of left, right, leading, trailing, centerX and width fixes the x axis as the equations say,
  and likewise vertically (`horizontal_attribute_pairs`, `vertical_attribute_pairs`). On a plain view
  `firstBaseline` is the top edge and `lastBaseline` the bottom edge (`baselines_of_a_plain_view`).
- U20. Size multipliers, of the superview or of the view itself, give `m × other + c`
  (`size_multiplier_of_superview`, `aspect_ratio_on_one_view`). A location multiplier scales the
  superview attribute's distance from its origin: `centerX` 0.5 × 150, `trailing` 0.75 × 300 - 5
  (`multiplier_on_center_attribute`, `multiplier_on_trailing_attribute`).
- U21. Each edge of a constrained frame lies on a multiple of 1/3 point, the nearest to the solved edge, and
  the size is the difference of the rounded edges; a half goes away from zero (-0.5 to -2/3)
  (`fractional_constants`, `centering_an_odd_size`). Three equal thirds of 100 are not moved
  (`three_equal_thirds`). The grid is that of the superview's coordinates: under frame-positioned parents at
  fractional origins, in no window and in one, the children's frames are the same multiples of 1/3, their
  positions in the root are not, and the parents' frames keep their fractions
  (`rounding_under_a_fractional_parent`).
- U22. A required bound holds; an optional equality inside it holds, outside it the value stops at the bound
  (`lower_bound_with_optional_equality`, `upper_bound_with_optional_equality`,
  `optional_equality_between_two_bounds`).
- U23. Of two conflicting optional equalities the higher wins wholly, also by one (999/998, 250/249)
  (`competing_optional_equalities`). With widths 70 at 800 and 60 at 700 filling 100, they are 70 and 30
  (`optional_chain_remainder`).
- U24. With the superview forced right-to-left, `leading` is measured from the right
  (`leading_with_right_to_left_superview`); with only the subview forced it stays at the left
  (`leading_with_right_to_left_subview_only`). `left` and `right` do not mirror
  (`left_and_right_under_right_to_left`). Siblings in a right-to-left parent of a left-to-right root are
  mirrored, and so is a view's `leading` to a right-to-left grandparent's through a left-to-right parent
  (`leading_under_right_to_left_ancestors`). Each recorded case follows the direction of the view that
  holds the constraint.
- U25. Between edge anchors the system spacing recorded is 8 per unit of multiplier: between siblings (8,
  16), from the superview's edge (8) and from its margins guide at 2 (16 past the margin of 8)
  (`system_spacing_between_siblings`, `system_spacing_from_container_edges`). Such a constraint reports
  multiplier 1 and constant 8 × the given multiplier (0.5, 1, 2, 3), between the two anchors' own items and
  attributes (`system_spacing_constraint_data`). Below a `lastBaselineAnchor` it is 8 too. With a center
  anchor as the argument the constant and the distance are 0: below a `centerYAnchor`, after a
  `centerXAnchor`, and `centerY` below `centerY` at multiplier 2; each reports multiplier 1
  (`system_spacing_from_baselines_and_centers`).
- U26. Two equal-width spacer guides between three 50-wide views in 310 are 80 wide each
  (`equal_spacer_guides`).

### Margins and safe area

- U27. A detached view has margins of 8 on each side, `preservesSuperviewLayoutMargins` false and
  `insetsLayoutMarginsFromSafeArea` true (`margins_of_detached_views`). Set margins, negative and zero ones
  too, read back, and the guide is the bounds inset by them (`margins_set_and_negative`,
  `views_pinned_to_margins_guide`). The initializer's `...Margin` and `...WithinMargins` attributes of the
  second item solve against the margins, and read back as those attributes
  (`margin_attributes_in_the_initializer`, `leading_and_trailing_margin_attributes`).
- U28. Views pinned to the margins guide move as in U15 (`margin_change_moves_pinned_view`).
- U29. Under parent margins of 20, preserving children inset by 0, 10 and 30 have margins 20, 10 and 8
  (`preserved_superview_margins`). At inset 10, a child whose own margins are 4 has 10 and one whose own
  are 15 has 15; the guide is the bounds inset by them (same golden).
- U30. In a window, the root's safe-area guide is (0, 62, 402, 778) and its margins (62, 16, 34, 16) in
  top, left, bottom, right order. A full-size child has the same guide and margins (70, 8, 42, 8); a child at
  y 20 has guide (0, 42, 100, 158) and margins (50, 8, 8, 8); a child wholly inside has its bounds and 8
  (`safe_area_of_root_and_children`). Views pinned to the root's guides follow them
  (`views_pinned_to_safe_area_guide`). Additional insets (15, 25, 35, 45) give guide (25, 77, 332, 728) and
  margins (77, 41, 69, 61) (`additional_safe_area_insets`). A child with
  `insetsLayoutMarginsFromSafeArea` false has 8; without the system minimum the root has (62, 0, 34, 0), and
  without both 0 (`margins_without_safe_area_or_system_minimum`).
- U31. See the departures above. After a forced pass the detached guide reads (0, 0, 120, 90) and the
  margins guide (8, 8, 104, 74); views pinned to them have those frames
  (`detached_safe_area_guide_with_bounds_origin`).

### Intrinsic size

- U32. Hugging is 250 and compression resistance 750 on both axes, for a plain view and the subclass; a
  plain view's intrinsic size is (-1, -1) (`content_priorities_of_plain_and_sized_views`). Each axis and
  kind is set separately, up to required (`content_priorities_set_per_axis`).
- U33. Pinned at leading and top only, the view takes its intrinsic size (`intrinsic_size_with_corner_pins`).
  A dimension with `noIntrinsicMetric` follows the constraints (`intrinsic_no_metric_dimension`). Intrinsic
  (0, 0) and (-20, -30) both give size zero (`intrinsic_zero_and_negative`).
- U34. Required sizes beat the intrinsic size both ways (`required_size_against_intrinsic_size`). Over an
  intrinsic width of 60, 150 wins at 251 and not at 249; 20 wins at 751 and not at 749
  (`optional_width_against_intrinsic_priorities`).
- U35. The view with the hugging priority lower by one stretches by all of the excess, and the one with the
  compression priority lower by one shrinks by all of the deficit, on both axes (`hugging_decides_*`,
  `compression_decides_*`). A later change applies as in U15 (`content_priority_change_after_layout`).
- U36. A changed intrinsic size without `invalidateIntrinsicContentSize()` leaves the frame at the next
  `layoutIfNeeded()`; after the call it applies as in U15 (`invalidated_intrinsic_size`).
- U37. Constraints act on the alignment rectangle: with insets (5, 10, 15, 20), a constrained rectangle
  (50, 60, 100, 80) gives frame (40, 55, 130, 100), and an intrinsic (60, 40) gives a frame of size (90, 60)
  (`alignment_insets_under_constraints`). `alignmentRect(forFrame:)` insets by them and
  `frame(forAlignmentRect:)` outsets; a plain view's are zero (`alignment_rect_conversion`).

### Passes and fitting size

- U38. `updateConstraints()` runs on grandchild, child, parent, all before `layoutSubviews()`. In a window the
  parent alone then lays out, none needs an update afterwards, and a second `setNeedsLayout()` pass lays out
  the parent only (`update_and_layout_pass_order_in_window`). In no window parent and child lay out, the
  parent still needs an update, and the second pass updates it again
  (`update_and_layout_pass_order`). `updateConstraintsIfNeeded()` on the parent calls child then parent. It
  did so in no window after a `layoutIfNeeded()`, and in a window where both still reported needing an
  update after a layout pass; after that, a request by the child alone made both report it and both ran,
  and in the window neither needed one afterwards (`update_constraints_if_needed`).
- U39. A container of fixed children fits (130, 50) compressed and expanded, without changing its frame or
  the children's (`fitting_size_of_fixed_children`). Without constraints every target returns the view's own
  size (`fitting_size_without_constraints`). Within required bounds (60, 40) to (210, 100), targets are
  clamped to the bounds, and compressed and expanded give the bounds. Against optional sizes of 250, the
  target wins on an axis fitted at required or 251, and the constraint wins at `fittingSizeLevel` or 249.
  The one-argument `systemLayoutSizeFitting(_:)` lets the constraints of 250 win on both axes
  (`fitting_priorities_and_target_size`).

## Not probed

- Which view's direction decides `leading` when both items are forced right-to-left and the holding view is
  not: two such siblings in a left-to-right parent would settle it.
- Rounding under a parent that constraints themselves place at a fractional position, and at other display
  scales.
- System spacing with a `firstBaselineAnchor`, and from a center anchor with other relations.
- Whether `updateConstraintsIfNeeded()` calls any view when nothing was requested since its last update.
- Ambiguous and contradictory sets, `hasAmbiguousLayout`, `exerciseAmbiguityInLayout()`,
  `constraintsAffectingLayout(for:)`: left to a later area.
- Documented exceptions: activation without a common ancestor, invalid attribute pairs, mixing
  leading with left, a priority outside (0, 1000], a change between required and optional after
  installation. A later item that needs their boundary gives each a probe of its own.
- The visual format language of `constraints(withVisualFormat:...)`: only that it compiles.
- `description` of constraints and guides; `NSCoding` round trips.

## Notes for the probes

- No probe depends on a font: views are plain `UIView`s or the probe's own subclass, without labels,
  buttons or other controls.
- Give the root a `frame` and leave its `translatesAutoresizingMaskIntoConstraints` true; set it false on
  every constrained subview. Check that each set is sufficient and free of conflict: two independent
  required relations per axis per view or guide, counting intrinsic size.
- A conflict printed by the system would mean the probe is wrong, not an answer to record.
- Activate, then call `layoutIfNeeded()` on the root, unless the probe asks about the time before.
- At most 120 public probes, ten of them the compile probes above. Several numbered points fit in one probe
  (U1, U3 with U4, U8, U19); cases that may end the process (U20) get probes of their own.
