<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIView

`api-docs/UIKit.json` holds every member that the page of `UIView`
(https://developer.apple.com/documentation/uikit/uiview) and its page of deprecated symbols
(https://developer.apple.com/documentation/uikit/uiview-deprecated-symbols) list, with the nested types and
their members, so `membersTranscribed` is true. Read on 2026-12-19, one page at a time. The memo
`docs/spec/UIKit/UIView.md` is about the view as a hierarchy over its layer and was written before that. Where its
"Scope" counts the entries, gives the flag of `UIView` as false, or puts `UIResponder` and `UIWindow` in this area,
`api-docs` is right. The results of the area's earlier probes are under `UIKit/UIView` in `docs/known-gaps.md`.

## `overrideUserInterfaceStyle`

Stored, and inherited by the subviews. It reaches a dynamic `backgroundColor`, a `UILabel` the target draws, SwiftUI's `colorScheme` in a hosting view and the dimming behind a sheet
([SwiftUI/Sheet](../SwiftUI/Sheet.md#drawing)). Other colors, the tint and `traitCollection` do not follow it, and `backgroundColor` still answers the resolved color.
A control, a navigation bar, a search bar, a text view or a template image shown under a dark style keeps the light colors the target draws it in (SwiftUI/List).

## Entries without specified behavior

Transcribed for the inventory. The memo says nothing of what they do, and their compile probes observe the
declaration only.

- Creation, archiving and state: `init(coder:)`, `encode(with:)`, `restorationIdentifier`, `encodeRestorableState(with:)`,
  `decodeRestorableState(with:)`.
- Appearance: `isOpaque`, `tintAdjustmentMode`, `clearsContextBeforeDrawing`, `mask`, `cornerConfiguration`,
  `effectiveRadius(corner:)`, `hoverStyle`.
- Geometry: `anchorPoint`, `transform3D`, `contentScaleFactor`, `contentMode`, `autoresizesSubviews`,
  `autoresizingMask`, `sizeThatFits(_:)`, `sizeToFit()`. The default controller view's initial
  mask can be read (AppLaunch Q14); the public setter and general autoresizing remain unimplemented.
- Events: `isExclusiveTouch` (hit-testing, `isUserInteractionEnabled` and the gesture recognizer members
  are specified in `docs/spec/UIKit/TouchEvents.md`), interactions, focus, motion effects.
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

## Target hierarchy and geometry

The hierarchy, layout pass and layer-backed model are present on the target.
The release, reentrant hierarchy mutation, non-finite geometry and singular
conversion cases recorded in the UIView memo pass, as do the structural
snapshots. `make conform FILTER=UIKit/UIView` reported **508/607 PASS (99 FAIL)**.
All nine supplemental teardown and conversion probes pass. The remaining
failures are listed below.

## Target dependencies

The target now implements the hierarchy and its model geometry. The following
public probes have a compile-time dependency on a type or module that the target
does not declare. A type check with the target compiler confirmed the missing
UIKit and QuartzCore declarations. The probes are retained in the area.

- SwiftUI `Animation` (UIKit cannot depend on SwiftUI, which imports UIKit): `compile_UIView_animate_changes_completion`.
- AppIntents: `compile_UIView_appEntityIdentifier`,
  `compile_UIView_appEntityUIElementProvider`, `compile_UIView_conforms_AppEntityAnnotatable`.
- `CALayerDelegate`: `compile_UIView_conforms_CALayerDelegate`, `init_default`,
  `init_frame`, `init_negative`. The initialization probes also record the
  backing layer's public delegate, whose declaration waits for that protocol.
- Pattern colors (`CGPattern` and the pattern-color initializer and drawing support in UIColor): `tint_pattern_boundary`.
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
- `NSDirectionalEdgeInsets`: `compile_UIView_directionalEdgeInsets_for`, `compile_UIView_directionalLayoutMargins`.
- `UIInteraction`: `compile_UIView_addInteraction`, `compile_UIView_removeInteraction`, `compile_UIView_interactions`.
- `UIMotionEffect`: `compile_UIView_addMotionEffect`, `compile_UIView_removeMotionEffect`, `compile_UIView_motionEffects`.
- `UICornerConfiguration`, `UIRectCorner`: `compile_UIView_cornerConfiguration`, `compile_UIView_effectiveRadius_corner`.
- `UIUserInterfaceLayoutDirection`: `compile_UIView_effectiveUserInterfaceLayoutDirection`,
  `compile_UIView_userInterfaceLayoutDirection_for`, `compile_UIView_userInterfaceLayoutDirection_for_relativeTo`.
- `UIViewPrintFormatter`: `compile_UIView_draw_for`, `compile_UIView_viewPrintFormatter`.
- `UIFocusEffect` and `UIFocusGroupPriority`: `compile_UIView_focusEffect`, `compile_UIView_focusGroupPriority`.
- `UIHoverStyle`: `compile_UIView_hoverStyle`.
- `UIContentSizeCategory`: `compile_UIView_maximumContentSizeCategory`, `compile_UIView_minimumContentSizeCategory`.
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

The affected QuartzCore area was also judged after the conversion change.
`make conform FILTER=QuartzCore/CALayer` reported 365/393 PASS (28 FAIL).
Every remaining failure was already documented in [CALayer](../QuartzCore/CALayer.md).

- Review finding open, not verified against the oracle: `Sources/UIKit/UIView.swift`:973: UIView.overrideUserInterfaceStyle: the getter on a subview of an overridden view, a dynamic backgroundColor after the view moves into or out of an overridden superview, and the value backgroundColor answers under a dark override.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIView.swift`:518: A layer.backgroundColor written after a dynamic UIView.backgroundColor, in a window whose overrideUserInterfaceStyle was set.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIView.swift`:1132: The calls a view gets on a change
  of effective style follow Apple's Dark Mode page and have no golden. Unobserved: for a plain `UIView` subclass with
  `draw(_:)` in a key window, the order of `layoutSubviews()`, `draw(_:)` (with
  `UITraitCollection.current.userInterfaceStyle`) and `tintColorDidChange()` (with an unchanged fixed `tintColor` too)
  when `overrideUserInterfaceStyle` is set to `.dark` on the view, then on its superview, then back to `.unspecified`,
  and when the view is added under a dark parent.

## `isMultipleTouchEnabled`

Open, not verified against the oracle. The target answers false on every new view (D22 of
[TouchEvents](../../spec/UIKit/TouchEvents.md)) and stores what is set; only the compile probe observes the member. A
recording would read the default on a new `UIView`, `UIScrollView`, `UIImageView`, `UIControl`, `UISwitch`, `UISlider`,
`UITextField`, `UIWindow` and the view of a `UIHostingController`, and read it back after setting true and then false.
A class whose default is true would take a second finger on the simulator that the target drops.

- Review finding open, not verified against the oracle: `Sources/UIKit/UIView.swift`:614: UIView.tintColorDidChange(): the number of calls a view with the inherited default tint gets when it is added to a superview whose tintAdjustmentMode is .dimmed, or moved from such a superview to a normal one.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIView.swift`:357: UIView.tintColor under a dark user interface style with the default tint: the value of a view whose tintAdjustmentMode is .dimmed, and of a subview of such a view that sets its own mode to .normal.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIView+EndEditing.swift`:6: `UIView.endEditing(_:)`: its return value when nothing inside the receiver is first responder, and what `true` does to a responder that refuses to resign, are not verified against the oracle.

## `UILabel.backgroundColor` default

Open, not verified against the oracle. The recording of `Tests/XcodeGenRecordingApp` (`recorded-trees.json`) shows
only that two `UILabel(frame:)` labels, read in a window, answer a clear color (components 0, 0, 0, 0). The target
sets a clear color in `init(frame:)`, so it also gives it before a window and for `UILabel()` and subclasses, which
is not recorded. A probe would read `backgroundColor` (nil, or the components) and `layer.backgroundColor` for
`UILabel(frame:)`, `UILabel()` and a `UILabel` subclass, at once and again after they are added to a window and laid
out.
