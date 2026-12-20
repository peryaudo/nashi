<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIView

`api-docs/UIKit.json` holds every member that the page of `UIView`
(https://developer.apple.com/documentation/uikit/uiview) and its page of deprecated symbols
(https://developer.apple.com/documentation/uikit/uiview-deprecated-symbols) list, with the nested types and
their members, so `membersTranscribed` is true. Read on 2026-12-19, one page at a time. The memo
`docs/spec/UIKit/UIView.md` is about the view as a hierarchy over its layer and was written before that. Where its
"Scope" counts the entries, gives the flag of `UIView` as false, or puts `UIResponder` and `UIWindow` in this area,
`api-docs` is right. The results of the area's earlier probes are under `UIKit/UIView` in `docs/known-gaps.md`.

## Entries without specified behavior

Transcribed for the inventory. The memo says nothing of what they do, and their compile probes observe the
declaration only.

- Creation, archiving and state: `init(coder:)`, `encode(with:)`, `restorationIdentifier`, `encodeRestorableState(with:)`,
  `decodeRestorableState(with:)`.
- Appearance: `isOpaque`, `tintAdjustmentMode`, `clearsContextBeforeDrawing`, `mask`, `cornerConfiguration`,
  `effectiveRadius(corner:)`, `overrideUserInterfaceStyle`, `hoverStyle`.
- Geometry: `anchorPoint`, `transform3D`, `contentScaleFactor`, `contentMode`, `autoresizesSubviews`,
  `autoresizingMask`, `sizeThatFits(_:)`, `sizeToFit()`. The default controller view's initial
  mask can be read (AppLaunch Q14); the public setter and general autoresizing remain unimplemented.
- Events: `isMultipleTouchEnabled`, `isExclusiveTouch` (hit-testing, `isUserInteractionEnabled` and the gesture recognizer members
  are specified in `docs/spec/UIKit/TouchEvents.md`), interactions, `endEditing(_:)`, focus, motion effects.
- Layout: margins, the safe area, constraints, anchors, layout guides, `LayoutRegion`, `ReservedRegion`, the
  layout and constraint passes, the fitting sizes, layout direction, the keyboard layout guide.
- Updates: trait overrides and updates, the property update pass, `Invalidating` and `Invalidations`.
- Drawing: `draw(_:)`, `draw(_:for:)`, the `setNeedsDisplay` methods, `viewPrintFormatter()`, the three snapshot
  methods.
- Animation: the block, spring, key frame and transition methods, the SwiftUI `animate(_:changes:completion:)`, the
  `begin`/`commit` methods, and the option types.
- Accessibility and large content, content size limits, `appEntityIdentifier`, `appEntityUIElementProvider`.
- The conformances beyond the six of the memo.

## Entries without a compile probe

- Introduced after the pinned iOS 26.2, so the oracle cannot build them: `ReservedRegion` with its members,
  nested types and conformances, `reservedRegions(kind:options:)`, the four `LayoutRegion.bar` methods, and the
  conformances to `CLBodyIdentifiable` and `CMBodyIdentifiable`.
- Deprecated in iOS 13.0 or 9.0: the `begin`/`commit` animation methods with their setters, and
  `forBaselineLayout()`. `setAnimationsEnabled(_:)` and `areAnimationsEnabled` stand on the same page but are not
  deprecated, and have compile probes.

## Not entries of this area

- `Copyable` and `Escapable`, which pages list under "Conforms To" and every type has, get no entry, as elsewhere.
- Types of UIKit that the members name (`UILayoutGuide`, `NSLayoutConstraint`, `UICornerConfiguration`,
  `UITraitOverrides`, `UIViewInvalidating`, `UIInteraction` and so on) belong to areas of their own and are not
  transcribed here. The requirements a view gets from its protocols, which its page does not list, belong to
  those protocols. The nested raw-value types' `rawValue` requirements are included in the inventory,
  with the corresponding `*_raw_values` probes recording the getters as well as construction.
  The `NSCoding.encode(with:)` requirement is also included for `UIView`, whose conformance is
  checked by `compile_UIView_conforms_NSCoding`.
- `UIResponder` and `UIWindow` have entries made by other areas, in the areas `UIKit/UIResponder` and `UIKit/UIWindow`, with
  `membersTranscribed` false. Their compile probes stay in this area.

## How availability was recorded

- Many pages name iOS without a version; their `availability` leaves the version out.
- The page of `UIView` gives no version for a conformance. Where the protocol's page names a later version than
  the class has, the entry has the protocol's. `AppEntityAnnotatable`
  (https://developer.apple.com/documentation/appintents/appentityannotatable) is from iOS 18.2, but the member
  that fulfills it is from iOS 18.4
  (https://developer.apple.com/documentation/uikit/uiview/appentityidentifier), so the entry says 18.4.

## Unspecified: confirm with a probe

- The iOS oracle compiler rejected `UIView:NSTouchBarProvider` because AppKit could not be imported.
  It also rejected `UIView:AppEntityAnnotatable`, `appEntityIdentifier` and the provider types
  `AppEntityUIElementsContext` and `AppEntityUIElement` after importing AppIntents. These four entries
  retain their documented declarations and other platform availability, but have `availability.iOS: null`
  and no linked compile probe. Their repaired probes check module availability, the runtime conformance
  query, or the related `EntityIdentifier` type. They cannot attest the missing declarations. The
  compiler diagnostics are the evidence for the inventory correction.
- The oracle compiler required escaping animation closures in the three duration-based `animate`
  forms, the spring damping form, both keyframe animation forms and `addKeyframe`. Their inventory
  declarations and compile probes now mark the animation parameter `@escaping`.
- `animate(_:changes:completion:)` takes an `Animation` of SwiftUI
  (https://developer.apple.com/documentation/uikit/uiview/animate(_:changes:completion:)). Its compile probe
  tells whether importing UIKit and SwiftUI is enough.
- `animateKeyframes(withDuration:delay:options:animations:)`, the asynchronous form, is shown on the page of the form
  with a completion handler
  (https://developer.apple.com/documentation/uikit/uiview/animatekeyframes(withduration:delay:options:animations:completion:)).
  No other animation page shows one. Compile probes tell the two forms apart by the type each is assigned to.

## Target structural snapshots

The hierarchy, layout pass and layer-backed model are present on the target.
`make conform FILTER=UIKit/UIView` reported **483/598 PASS (115 FAIL)**.
The seven structural snapshots `snapshot_clips`, `snapshot_order`,
`snapshot_transform`, `snapshot_subclass`, `snapshot_visibility`, `snapshot_nested`
and `snapshot_tint` passed. Focused runs of `init_subclass` and
`callbacks_parent_release` each reported 1/1 PASS. All 30 additional runtime probes and the 48 formerly trapping compile
probes passed. All remaining failures are listed below.

## Callback mutation, teardown and non-finite geometry

The item leaves these boundary probes and their goldens intact.

- `callbacks_parent_release_will_reparent_sibling` and
  `callbacks_parent_release_did_reparent_sibling` both fail. The oracle
  records ten callbacks (four on B), B detached from both its view and
  layer parent, and only the original child in the destination after
  release. The target records six callbacks (two on B), B's view and layer
  parent as the destination, and two children remaining in its subviews.
  The target skips children already moved away during teardown.
- `callbacks_parent_release` and `callbacks_window_release` pass. The
  target matches the oracle's detachment and callback sequence for the
  retained child and the retained window subtree respectively.
- `will_move_add_sibling`, `will_move_remove_earlier_sibling`,
  `will_move_reparent`, `did_add_remove` and `did_add_reorder` pass. The
  target matches the recorded nested hierarchy operations and final view
  and layer orders, including the cached intermediate destination list in
  `will_move_reparent`.
- `alpha_nan`, `alpha_infinity`, `alpha_infinity_negative`,
  `frame_infinity`, `frame_infinity_x_negative`, `frame_infinity_y_positive`,
  `frame_infinity_y_negative`, `bounds_infinity`, `bounds_infinity_x_negative`,
  `bounds_infinity_y_positive`, `bounds_infinity_y_negative`,
  `bounds_infinity_width_positive`, `bounds_infinity_width_negative`,
  `bounds_infinity_height_positive`, `bounds_infinity_height_negative`,
  `center_infinity`, `center_infinity_x_negative`, `center_infinity_y_positive`,
  `center_infinity_y_negative` pass. The target matches the recorded
  non-finite opacity, origins and sizes and accompanying layer values.
- `transform_infinity`, `transform_infinity_a_negative`,
  `transform_infinity_b_positive`, `transform_infinity_b_negative`,
  `transform_infinity_c_positive`, `transform_infinity_c_negative`,
  `transform_infinity_d_positive`, `transform_infinity_d_negative`,
  `transform_infinity_tx_positive`, `transform_infinity_tx_negative`,
  `transform_infinity_ty_positive`, `transform_infinity_ty_negative`,
  `transform_nan`, `transform_nan_b`, `transform_nan_c`, `transform_nan_d`,
  `transform_nan_tx` and `transform_nan_ty` pass. The target matches the
  oracle's retained non-finite affine components and infinite frame sentinel.
- `convert_point_singular` passes. Both record the finite point (125,80)
  when converting into the zero-scale view.

## Target dependencies

The target now implements the hierarchy and its model geometry. The following
public probes have a compile-time dependency on a type or module that the target
does not declare. A type check with the target compiler confirmed the missing
UIKit and QuartzCore declarations. The probes are retained in the area.

- SwiftUI `Animation`: `compile_UIView_animate_changes_completion`.
- AppIntents: `compile_UIView_appEntityIdentifier`,
  `compile_UIView_appEntityUIElementProvider`, `compile_UIView_conforms_AppEntityAnnotatable`.
- `CALayerDelegate`: `compile_UIView_conforms_CALayerDelegate`, `init_default`,
  `init_frame`, `init_negative`. The initialization probes also record the
  backing layer's public delegate, whose declaration waits for that protocol.
- `UIGraphicsImageRenderer`, `UIImage`, and pattern colors: `tint_pattern_boundary`.
- `UIViewInvalidating`: `compile_type_UIView_Invalidating`,
  `compile_type_UIView_Invalidations_Tuple`, `compile_UIView_Invalidations_Tuple_init`,
  `compile_UIView_Invalidating_init_wrappedValue_1`, `compile_UIView_Invalidating_init_wrappedValue_2`,
  `compile_UIView_Invalidating_init_wrappedValue_3`, `compile_UIView_Invalidating_init_wrappedValue_4`,
  `compile_UIView_Invalidating_init_wrappedValue_5`, `compile_UIView_Invalidating_init_wrappedValue_6`,
  `compile_UIView_Invalidating_init_wrappedValue_7`, `compile_UIView_Invalidating_init_wrappedValue_8`,
  `compile_UIView_Invalidating_init_wrappedValue_9`, `compile_UIView_Invalidating_init_wrappedValue_10`,
  `compile_conformances_UIView_Invalidations_Configuration`,
  `compile_conformances_UIView_Invalidations_Constraints`,
  `compile_conformances_UIView_Invalidations_Display`,
  `compile_conformances_UIView_Invalidations_IntrinsicContentSize`,
  `compile_conformances_UIView_Invalidations_Layout`,
  `compile_conformances_UIView_Invalidations_Properties`,
  `compile_conformances_UIView_Invalidations_Tuple`.
- `NSLayoutConstraint` and `UILayoutPriority`: `compile_UIView_addConstraint`,
  `compile_UIView_addConstraints`, `compile_UIView_removeConstraint`, `compile_UIView_removeConstraints`,
  `compile_UIView_constraints`, `compile_UIView_constraintsAffectingLayout_for`,
  `compile_UIView_contentCompressionResistancePriority_for`, `compile_UIView_contentHuggingPriority_for`,
  `compile_UIView_setContentCompressionResistancePriority_for`, `compile_UIView_setContentHuggingPriority_for`,
  `compile_UIView_systemLayoutSizeFitting_withHorizontalFittingPriority_verticalFittingPriority`.
- `NSLayoutXAxisAnchor`, `NSLayoutYAxisAnchor`, and `NSLayoutDimension`:
  `compile_UIView_bottomAnchor`, `compile_UIView_centerXAnchor`, `compile_UIView_centerYAnchor`,
  `compile_UIView_firstBaselineAnchor`, `compile_UIView_heightAnchor`, `compile_UIView_lastBaselineAnchor`,
  `compile_UIView_leadingAnchor`, `compile_UIView_leftAnchor`, `compile_UIView_rightAnchor`,
  `compile_UIView_topAnchor`, `compile_UIView_trailingAnchor`, `compile_UIView_widthAnchor`.
- `UILayoutGuide` and `UIKeyboardLayoutGuide`: `compile_UIView_addLayoutGuide`,
  `compile_UIView_removeLayoutGuide`, `compile_UIView_layoutGuide_for`, `compile_UIView_layoutGuides`,
  `compile_UIView_layoutMarginsGuide`, `compile_UIView_readableContentGuide`,
  `compile_UIView_safeAreaLayoutGuide`, `compile_UIView_keyboardLayoutGuide`.
- `UIEdgeInsets` and `NSDirectionalEdgeInsets`: `compile_UIView_alignmentRectInsets`,
  `compile_UIView_directionalEdgeInsets_for`, `compile_UIView_directionalLayoutMargins`,
  `compile_UIView_edgeInsets_for`, `compile_UIView_largeContentImageInsets`, `compile_UIView_layoutMargins`,
  `compile_UIView_resizableSnapshotView_from_afterScreenUpdates_withCapInsets`, `compile_UIView_safeAreaInsets`.
  Of these types `UIEdgeInsets` is declared by `UIKit/UIScrollView`. `UIKit/UIViewController` specifies `safeAreaInsets`.
- `UIGestureRecognizer` and `UIEvent` are declared by `UIKit/TouchEvents`, whose landing has to run
  `compile_UIView_addGestureRecognizer`, `compile_UIView_removeGestureRecognizer`, `compile_UIView_gestureRecognizerShouldBegin`,
  `compile_UIView_gestureRecognizers`, `compile_UIView_hitTest_with` and `compile_UIView_point_inside_with` again.
- `UIInteraction`: `compile_UIView_addInteraction`, `compile_UIView_removeInteraction`, `compile_UIView_interactions`.
- `UIMotionEffect`: `compile_UIView_addMotionEffect`, `compile_UIView_removeMotionEffect`, `compile_UIView_motionEffects`.
- `UICornerConfiguration`, `UIRectCorner`: `compile_UIView_cornerConfiguration`, `compile_UIView_effectiveRadius_corner`.
- `UISemanticContentAttribute` and `UIUserInterfaceLayoutDirection`: `compile_UIView_semanticContentAttribute`,
  `compile_UIView_effectiveUserInterfaceLayoutDirection`, `compile_UIView_userInterfaceLayoutDirection_for`,
  `compile_UIView_userInterfaceLayoutDirection_for_relativeTo`.
- `UIViewPrintFormatter`: `compile_UIView_draw_for`, `compile_UIView_viewPrintFormatter`.
- `UIFocusEffect` and `UIFocusGroupPriority`: `compile_UIView_focusEffect`, `compile_UIView_focusGroupPriority`.
- `UIHoverStyle`: `compile_UIView_hoverStyle`.
- `UIImage`: `compile_UIView_largeContentImage`.
- `UIContentSizeCategory`: `compile_UIView_maximumContentSizeCategory`, `compile_UIView_minimumContentSizeCategory`.
- `UIUserInterfaceStyle`: `compile_UIView_overrideUserInterfaceStyle`.
- `UITraitOverrides`: `compile_UIView_traitOverrides`.
- The corresponding UIKit protocols: `compile_UIView_conforms_UIAccessibilityIdentification`,
  `compile_UIView_conforms_UIActivityItemsConfigurationProviding`, `compile_UIView_conforms_UIAppearance`,
  `compile_UIView_conforms_UIAppearanceContainer`, `compile_UIView_conforms_UICoordinateSpace`,
  `compile_UIView_conforms_UIDynamicItem`, `compile_UIView_conforms_UIFocusEnvironment`,
  `compile_UIView_conforms_UIFocusItem`, `compile_UIView_conforms_UIFocusItemContainer`,
  `compile_UIView_conforms_UILargeContentViewerItem`, `compile_UIView_conforms_UIPasteConfigurationSupporting`,
  `compile_UIView_conforms_UIPopoverPresentationControllerSourceItem`, `compile_UIView_conforms_UIResponderStandardEditActions`,
  `compile_UIView_conforms_UITraitChangeObservable`, `compile_UIView_conforms_UITraitEnvironment`,
  `compile_UIView_conforms_UIUserActivityRestoring`.

The area judge also reported `class_names` as a reflection difference.
Swift reflects `UIKit.UIView`, `UIKit.UIWindow` and `UIKit.UIResponder` on the
target; the golden records `UIView`, `UIWindow` and `UIResponder`. The Objective-C
class names and the superclass check agree.

The affected QuartzCore area was also judged after the hierarchy change.
`make conform FILTER=QuartzCore/CALayer` reported 364/393 PASS (29 FAIL), with
exactly the previously documented failures in [CALayer](../QuartzCore/CALayer.md).
