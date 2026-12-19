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

- Creation, archiving and state: `init(coder:)`, `restorationIdentifier`, `encodeRestorableState(with:)`,
  `decodeRestorableState(with:)`.
- Appearance: `isOpaque`, `tintAdjustmentMode`, `clearsContextBeforeDrawing`, `mask`, `cornerConfiguration`,
  `effectiveRadius(corner:)`, `overrideUserInterfaceStyle`, `hoverStyle`.
- Geometry: `anchorPoint`, `transform3D`, `contentScaleFactor`, `contentMode`, `autoresizesSubviews`,
  `autoresizingMask`, `sizeThatFits(_:)`, `sizeToFit()`.
- Events: the interaction and touch settings, `hitTest(_:with:)`, `point(inside:with:)`, gesture recognizers,
  interactions, `endEditing(_:)`, focus, motion effects.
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
  those protocols.
- `UIResponder` and `UIWindow` have class entries only, in the areas `UIKit/UIResponder` and `UIKit/UIWindow`, with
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

The declarations used by `snapshot_clips`, `snapshot_order`,
`snapshot_transform`, `snapshot_subclass`, `snapshot_visibility`,
`snapshot_nested` and `snapshot_tint` are present on the target. All seven compiled and linked against the target
recorder and trapped in `UIView.init(frame:)` on direct execution. These probes await the hierarchy, layout, appearance and layer model
implementations in `UIKit/UIViewOnTarget` and `QuartzCore/CALayerOnTarget`.
