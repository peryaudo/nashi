<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/LayoutConstraints: known gaps

A baseline area: nothing is implemented on the target.

## Not transcribed

- `NSLayoutAnchor.item`, `name`, `hasAmbiguousLayout` and `constraintsAffectingLayout`: the UIKit pages
  (under <https://developer.apple.com/documentation/uikit/nslayoutanchor>) give only Objective-C
  declarations and no description or availability, so no Swift declaration is known.
- `UILayoutGuide()`: no page for the initializer (it answered 404); the class page only tells to
  instantiate a guide.
- Arithmetic on `UILayoutPriority`: the type's page lists none.
- `NSDirectionalEdgeInsets`, `UIKeyboardLayoutGuide`, `UITrackingLayoutGuide`: not part of this item.

## Not specified

- The visual format language behind `constraints(withVisualFormat:options:metrics:views:)`.
- Ambiguous and contradictory constraint sets and the members that diagnose them.
- The documented exceptions of activation, creation and priority changes.
