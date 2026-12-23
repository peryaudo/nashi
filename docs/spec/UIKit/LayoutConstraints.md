<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/LayoutConstraints

Spec memo for constraint-based layout: `NSLayoutConstraint` with its nested types, the layout anchors,
`UILayoutGuide`, `UILayoutPriority`, and what the constraint members of `UIView` do. A baseline area:
nothing under `Sources/`. Statements under "Documented behavior" are own-words summaries of the cited
pages. Oracle answers are the goldens
under `conformance/goldens/UIKit/LayoutConstraints/`; only "Observed" below states any of them.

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

## Unspecified: confirm with a probe

Each point is phrased so that the recorded values separate the open answers.

### Values and new objects

- U1. The raw values of every case of `Attribute`, `Relation`, `Axis`, every `FormatOptions` constant and
  every `UILayoutPriority` constant. Each domain is finite and no documented rule generates it, so it is
  recorded whole, one datum per member. `init?(rawValue:)` of an enum just outside its values: nil or not.
- U2. `UILayoutPriority` made from 0, -1, 1001, 999.5: the raw value kept (as given or clamped); ordering
  with `<`.
- U3. A constraint from the initializer, between two views and with `nil`/`notAnAttribute`: `isActive`,
  `priority`, `identifier`, `shouldBeArchived`; identity of `firstItem`/`secondItem` with the views passed;
  attributes, relation, multiplier and constant as read back (for the constant form, the multiplier given
  as 1: read as 1 or 0); `firstAnchor`/`secondAnchor` present or nil and equal (`==`, `===`) to the
  views' anchors.
- U4. The same data for a constraint from each anchor method family, including `equalToConstant`
  (`secondItem`, `secondAttribute`, `multiplier`) and a dimension pair with multiplier and constant. Which
  item and attribute each of the 12 view anchors reports.
- U5. Anchors of guides: whether `firstItem` is the guide, and whether an anchor of `layoutMarginsGuide`
  reports `.left` of the guide or `.leftMargin` of the view.
- U6. Anchor identity: two reads of `view.topAnchor` identical, equal or neither; two equal calls of
  `constraint(equalTo:)` giving distinct unequal constraints or not.
- U7. `anchorWithOffset(to:)`: what a constraint on the returned dimension reports and the frames it gives,
  including receiver and argument in the reverse order (negative space).

### Activation and holding view

- U8. Which view's `constraints` receives a constraint between: siblings; child and parent; cousins (the
  grandparent or higher); a view and itself (width constant, aspect ratio: the view or its superview); a
  view and a guide of the same view; a guide and the owning view's superview; two guides of one view. Each
  checked on every view of the tree.
- U9. Order in `constraints` after activating several one by one and by `activate(_:)`; setting
  `isActive = true` twice (one occurrence or two); `false` on an inactive one.
- U10. `addConstraint(_:)` sets `isActive`; on an ancestor above the closest one, which view holds it and
  whether `isActive = false` removes it from there; `removeConstraint(_:)` on a view that does not hold it
  leaves it active or not.
- U11. `removeFromSuperview()` of a constrained subview: `isActive` and `constraints` of constraints to the
  parent, to a sibling, and of the view's own width; adding it back restores them or not. Moving it to
  another parent; moving a whole subtree (internal constraints kept or not).
- U12. `removeLayoutGuide(_:)`: constraints on the guide afterwards; adding a guide already owned by
  another view moves it or not; `layoutGuides` order, and whether reading `safeAreaLayoutGuide` or
  `layoutMarginsGuide` adds an element there; `identifier` and `owningView` of those two.
- U13. `constraints` of a parent and child with `translatesAutoresizingMaskIntoConstraints` true, before
  and after layout: the number of entries (0, or system-made ones). The default of the property and of
  `requiresConstraintBasedLayout`.

### When frames change

- U14. Frames right after activation (unchanged or already solved) and after `layoutIfNeeded()` on the
  holding view; whether a hierarchy in no window is solved at all; what `layoutIfNeeded()` on the
  constrained leaf alone does.
- U15. Changing `constant` or an optional priority, deactivating one of a sufficient pair while activating
  its replacement: frames before and after the next `layoutIfNeeded()`; `layoutSubviews()` counts of the
  holding view.
- U16. Resizing a frame-positioned superview and laying out again. A constraint to a sibling positioned by
  `frame` (translates true). A frame written to a constrained view: kept until the next layout pass or
  until a change that dirties layout.
- U17. A constrained view with a non-identity `transform`: `frame`, `bounds`, `center`.
- U18. Guide `layoutFrame` before the first layout, after it, and as read inside `layoutSubviews()`.

### Solutions

All sets have exactly one solution. Record `frame` of every view and `layoutFrame` of every guide.

- U19. Each pair of attributes that fixes an axis: left+width, right+width, leading+trailing,
  centerX+width, left+centerX; the same vertically, with `firstBaseline` and `lastBaseline` of a plain
  view (which edge they stand for).
- U20. Multipliers: width = m × superview width + c; aspect ratio on one view; centerX and trailing with a
  multiplier of a superview attribute. The guide forbids multipliers between location attributes, so this
  may end the process or be accepted [anatomy]; put each such case in a probe of its own.
- U21. Fractional results (width 100/3, an odd size centered, constant 0.1, -0.5 positions): rounded to
  the pixel grid (which direction, edges or sizes) or kept. Include a chain of three equal thirds.
- U22. Inequalities: required `>=` with optional `==` below, above and inside the bound; `<=` likewise;
  two inequalities with one optional equality between them.
- U23. Conflicting optional equalities of different priority (999 against 998, 250 against 249): the
  higher wins wholly. A chain where one optional constraint must give a remainder after a higher one.
- U24. `leading`/`trailing` anchors with `semanticContentAttribute` forced right-to-left on the
  superview, and separately on the subview only; `left`/`right` under the same.
- U25. System spacing between sibling views and between a view and its superview's edge or margins guide,
  multiplier 1 and 2: the distance. The multiplier and constant the constraint reports.
- U26. Guides used as spacers: two guides of equal width between three fixed views.

### Margins and safe area

- U27. `layoutMargins` and `layoutMarginsGuide.layoutFrame` of a plain detached view, after setting
  margins (also negative ones), and of a subview; frames pinned to the guide and by the initializer's
  `...Margin` and `...WithinMargins` attributes; what such a constraint reports.
- U28. Changing `layoutMargins` with subviews pinned to the guide moves them at the next layout.
- U29. `preservesSuperviewLayoutMargins` for a child flush with its parent and one inset by less and by
  more than the margin.
- U30. In a window with a view controller: `safeAreaLayoutGuide.layoutFrame` and `layoutMargins` of the
  root view, a full-size child, a child partly under the top inset, a child wholly inside; frames pinned to
  the guide; `additionalSafeAreaInsets`; `insetsLayoutMarginsFromSafeArea` false;
  `viewRespectsSystemMinimumLayoutMargins` false. The safe-area numbers themselves are the subject of
  `docs/spec/UIKit/UIViewController.md`.
- U31. The guide of a detached view equals its bounds (documented) for a nonzero bounds origin too.

### Intrinsic size

The probe's own `UIView` subclass returns a stored `intrinsicContentSize`; no system control, no text.

- U32. `contentHuggingPriority(for:)` and `contentCompressionResistancePriority(for:)` of a plain view and
  of the subclass, both axes: 250 and 750 or otherwise.
- U33. Subclass pinned only at top and leading: its frame. `noIntrinsicMetric` in one dimension with that
  dimension constrained. Negative values other than `noIntrinsicMetric`, and zero.
- U34. A required size against the intrinsic one in both directions. An optional equality larger than the
  intrinsic size at priority 249 and 251; a smaller one at 749 and 751.
- U35. Two adjacent subclass views filling a wider and a narrower parent with priorities differing by one:
  which stretches and which shrinks, on both axes. A priority changed after the first layout.
- U36. Changed intrinsic size with and without `invalidateIntrinsicContentSize()`; how often
  `intrinsicContentSize` is read is not to be recorded.
- U37. A subclass with nonzero `alignmentRectInsets` pinned to edges and given a width constraint: frame
  against the constrained rectangle; its intrinsic size includes the insets or not; `alignmentRect(forFrame:)`
  and `frame(forAlignmentRect:)`.

### Passes and fitting size

- U38. Order of `updateConstraints()` and `layoutSubviews()` in a tree of logging subclasses at a layout
  pass after `setNeedsUpdateConstraints()` (parent or child first); `needsUpdateConstraints()` before and
  after; a second pass without the request. Overrides call super.
- U39. `systemLayoutSizeFitting(_:)` of a container whose size follows from fixed children: compressed,
  expanded, and a target size with each fitting priority `required` or `fittingSizeLevel`; the view's frame
  afterwards; a container with no constraints.

## Observed

- On a root in no window, after a first layout, a changed constant, priority, margin, intrinsic size or a
  replaced constraint left the frames as they were at the next `layoutIfNeeded()` (goldens
  `constant_change_timing`, `optional_priority_change`, `margin_change_moves_pinned_view`,
  `invalidated_intrinsic_size`, `content_priority_change_after_layout`, `replacing_a_constraint`). The
  probes of U15, U28, U35 and U36 therefore also record a pass forced by `setNeedsLayout()` and the same
  steps on a root in a window; those records await the oracle.
- Guides first read after a layout pass, with no later pass, had a zero `layoutFrame` (goldens
  `margins_of_detached_views`, `detached_safe_area_guide_with_bounds_origin`). The probes of U27, U29 and
  U31 therefore read again after a forced pass; those records await the oracle.

## Not probed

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
