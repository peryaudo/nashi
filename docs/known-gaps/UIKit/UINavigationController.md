<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UINavigationController

What the area leaves out. The memo is `docs/spec/UIKit/UINavigationController.md`. `api-docs/UIKit.json` holds every member that the pages
of `UINavigationController`, `UINavigationBar` and `UINavigationItem` list
(https://developer.apple.com/documentation/uikit/uinavigationcontroller, .../uinavigationbar, .../uinavigationitem, read on 2026-12-20).
An entry named here has no specified behavior: it is inventory. "Traps" means `nashiUnimplemented`.

## Transitions

- Every animated change ends at once on the virtual clock. Intermediate frames, duration and curve are not reproduced.
- Custom transitions: the members of `UINavigationControllerDelegate`, which is a name without members (`membersTranscribed` false, area
  `UIKit/UINavigationControllerDelegate`, which no backlog item owns on 2026-12-20). `delegate` stores a weak reference. `willShow` and `didShow` are not declared.
  `UINavigationController.Operation` is declared and its raw values are asked; nothing uses it.
- The swipe back: `interactivePopGestureRecognizer`, `interactiveContentPopGestureRecognizer` trap.
- `hideShowBarDuration` traps.
- A tap on the back button pops on the target after the documentation and has a unit test. No probe can tap in the oracle's host app, so this is
  not verified against the oracle. The menu of a long press on it does not exist.

## Toolbars and hidden bars

- `isToolbarHidden` and `setToolbarHidden(_:animated:)` trap; `toolbar` is not declared. `UIViewController.hidesBottomBarWhenPushed` traps,
  `toolbarItems` and `setToolbarItems(_:animated:)` are not declared.
- `init(navigationBarClass:toolbarClass:)` traps.
- Hiding the navigation bar: `isNavigationBarHidden`, `setNavigationBarHidden(_:animated:)`, `hidesBarsOnTap`, `hidesBarsOnSwipe`,
  `hidesBarsWhenVerticallyCompact`, `hidesBarsWhenKeyboardAppears`, `barHideOnTapGestureRecognizer` trap.

## Bar appearance

- Declared and unimplemented: `standardAppearance`, `compactAppearance`, `scrollEdgeAppearance` and `compactScrollEdgeAppearance` of the bar
  and of the item. Their getters and setters trap, so no appearance can be given to a bar.
- Trap: `isTranslucent`, `barTintColor`, `titleTextAttributes`, `largeTitleTextAttributes`, `backIndicatorImage`,
  `backIndicatorTransitionMaskImage`, `shadowImage`.
- Declared and unimplemented: `barStyle`, `titleVerticalPositionAdjustment(for:)`, `backgroundImage(for:)`,
  `backgroundImage(for:barMetrics:)` and the setter of each of the three methods.
- The glass look of the bar and its button, and the effect at the edge of scrolled content, are not drawn. The explicit back-title label exposes text, font and frame but does not rasterize glyphs.
- `UIViewController.extendedLayoutIncludesOpaqueBars` traps and `edgesForExtendedLayout` is not declared; the content always extends under the bar.

## Back indicator

- A back button without a text has the views the oracle records (memo, N36). A button that shows a back title has no image view: no
  observation places the indicator beside a text, so none is drawn there either. Its title is drawn in the picture of a session only;
  `drawHierarchy` and `CALayer.render(in:)` do not show it, and its color on iOS is not recorded (the label's text color is used).
- Behind a back button without a text is a circle of 44 points in the light appearance
  ([memo](../../spec/SwiftUI/NavigationStack.md#the-shape-behind-the-back-button)); its fill is compared at four points by `SwiftUI/SystemFont/return_circle_fill_points`.
- The chevron is an icon of Material Symbols (PROMPT.md §2.2 item 10), not Apple's symbol; its shape is compared with no observation.
  In the light style it is painted in the recorded darkest color, under any tint; in the dark style a SwiftUI stack's mark has the recorded brightest color, and the mark
  of UIKit's bar, which is not observed there, the tint.
  It is painted as an ordinary image, since `CALayer` does not render template contents; the oracle's `image` and `renderingMode` are not
  recorded.
- The hidden image view has no image. Its white tint and the white view beside it are fixed; no dark-style observation exists.
- The indicator is not mirrored for right-to-left layout.

## Items beyond title and back button

- The left and right items are held (`docs/spec/UIKit/UIBarButtonItem.md`) but not drawn: a bar traps when it lays out an item with them.
- Declared and unimplemented: `backBarButtonItem`, `centerItemGroups`, `leadingItemGroups`, `trailingItemGroups`, `pinnedTrailingGroup`,
  `searchBarPlacementBarButtonItem`. `backBarButtonItem` traps when read or set, so the first source of D23 in the memo cannot be given.
- Not declared, for want of `UIAction`: `backAction`.
- Trap: `attributedTitle`, `largeTitle`, the four subtitle strings, `titleView`, `subtitleView`, `largeSubtitleView`, `prompt`,
  `style`, `customizationIdentifier`.
- Search: `searchController` is not declared; `hidesSearchBarWhenScrolling`, the two placement properties and the two permissions trap.
- Not declared, for want of their types: `additionalOverflowItems`, `overflowPresentationSource`, `titleMenuProvider`, `documentProperties`,
  `renameDelegate`.

## Other members

- `UINavigationBar.delegate` is not declared: `UINavigationBarDelegate` refines `UIBarPositioningDelegate`, which the target lacks.
- The layout of a bar without a navigation controller. Only its item stack is specified.
- Mac: `currentNSToolbarSection`, `behavioralStyle` and `preferredBehavioralStyle` are declared and unimplemented.
- Archiving and nibs: each `init(coder:)`, `UINavigationItem.encode(with:)`, and `init(nibName:bundle:)` with a name.
- `barHideOnSwipeGestureRecognizer` is not declared (`UIPanGestureRecognizer`).
- `UINavigationItem()`: the page lists no initializer without a title, so the target declares none.
- The large title moving into the bar while content scrolls (D21 of the memo). Only the state at rest after showing is specified.
  The inline title's container keeps alpha 0 whenever the bar is in large-title mode, so after content has scrolled the large
  title away the target's bar shows no title; when and how the simulator fades the inline one in is not recorded.
- Supported orientations, state restoration, and the presentation context.

## The types these members name

`Sources/UIKit/UIBarTypes.swift` declares them so that the members above build. They have no behavior, get compile probes and no value
probe, and have their entries under an area of their own name (`UIKit/UIBarMetrics` and so on), which no backlog item owns on 2026-12-20.

- `UIBarMetrics`, `UIBarPosition`, `UIBarStyle`, `UIBehavioralStyle`: every case the pages list. `init(rawValue:)`, `rawValue` and the
  deprecated names `landscapePhone`, `landscapePhonePrompt` and `blackOpaque` trap. The pages give no numbers and name a
  replacement for each deprecated name without saying that the two are equal. No golden records them.
- `UIBarButtonItem` belongs to `UIKit/UIBarButtonItem`: its gaps are in `docs/known-gaps/UIKit/UIBarButtonItem.md`.
- `UIBarButtonItemGroup`: `init(barButtonItems:representativeItem:)` only. Not declared: `init(coder:)` and every other member.
- `UINavigationBarAppearance`: `init()` only, which traps. Not declared: every other member, of its own or inherited.
- The superclass `UIBarAppearance` is not declared. On the target `UINavigationBarAppearance` derives from `NSObject` directly, so code that
  passes it as its superclass does not build.
- The conformances of `UIBarButtonItemGroup` and `UINavigationBarAppearance` (`NSCoding`, `NSCopying` and the UIKit protocols) are not
  declared, and they have no entries.

## The label

`UILabel` supports the title of the bar and inherited responder behavior (TextInput R1). Its entry is under `UIKit/UILabel` with
`membersTranscribed` false; `text` and `font` are the members declared. `init(frame:)` constructs the view, while `init(coder:)`
traps. Single-line navigation title drawing is implemented. Ordinary label drawing, back-button title drawing and color, multiline, truncation, configurable text color and alignment, and the remaining label-specific behavior are gaps.

## Structural snapshots

- At the time the first probes were written, ProbeKit on the target did not record label text in snapshots. The titled and untitled-large probes therefore
  snapshot the content's subtree only, and the `value_*` and `labels_*` probes compare the labels as values. SwiftUI/NavigationStack
  subsequently enabled recording the supported UILabel text and font properties on the target. The existing UIKit probes retain their original coverage.

## What the advance widths of the system font decide

The replacement face has other advance widths than the system font, so these are judged in `UIKit/SystemFont` by the probes named
`navigation_font_*`. On 2026-12-22 all of them pass except the two in the table below, which fail only by those advance widths: the
rule that places the labels is the one stated in the memo under "Layout rule of the title and back labels". No metrics model of the
system font's advances is planned for them (DECISIONS.md, the entry that rejects it for the first screen). Widths are in points, as
the goldens record them.

- The width at which a back title is taken or dropped follows the label widths. With the 288 2/3-point button and the 34.47-point
  inline title the oracle drops the back title at a bar of 379 points and takes it at 380. The `navigation_font_fit_*` and
  `navigation_font_hits_*` probes pass, but for other strings the target's boundary may lie elsewhere.

| Outside the tolerance | Oracle: text measured / label / side margin | Target |
|---|---|---|
| `navigation_font_labels_whitespace_only` | 29.063183 / 29.333333 / 186.333333 | 31.169434 / 31.333333 / 185.333333 |
| `navigation_font_value_root_untitled_large` | 7.105469 / 7.333333 / 16 leading, 378.666667 trailing | 9.446289 / 9.666667 / 16 leading, 376.333333 trailing |

The SystemFont judge reported the target's measured widths in both cases and the large label's rounded width. The other target
frame values in the table follow from the bar's three-pixel-per-point rounding and alignment rule. Both failures are due to glyph advances.

## Unfinished transitions

On the oracle an animated replacement, or an unanimated push made while an animated one runs, returns before the stack has reached its end:
the goldens of commit `db7445c7e9` give C, D, A, B at the return of the replacement by D, A, B, and A, B after the second of the mixed pushes.
The target ends each change at once and does not reproduce that state: the cause is that it has no transition with a duration (see
"Transitions" above). `replace_animated` and `mixed_pushes_one_turn` record the settled state and pass;
`push_animated` and `pop_animated` also read the stack at the return, where the oracle already gives the new one. No current probe reads an
unfinished stack.

Open, not verified against the oracle: `viewControllers`, `children` and `navigationBar.items` while a transition is unfinished. The two
goldens of `db7445c7e9` give `viewControllers` only. To settle it, record all three at the return of `setViewControllers([D, A, B], animated:
true)` from a shown stack A, B, C, and after an unanimated push made while an animated push runs, then again once the transition completes.

## Fit of a back title: unverified cases

The fit rule of the memo ("Layout rule of the title and back labels") comes from bars with an inline title shown as it was set. Each case
below is open, not verified against the oracle.

- Large titles. No golden establishes whether the rule reserves the width of the transparent inline title. To settle it, with
  `prefersLargeTitles` true push a controller whose previous item has a long explicit `backButtonTitle`, and record whether a back label
  exists and its frame at window widths around button width + inline title width + 2 * (side margin + 12), by font-relative relations.
- A current title that is shown altered. No golden fixes which string's width the bar reserves when the title is whitespace only (shown
  quoted) or holds a line break (shown on one line). To settle it, record near the boundary whether a long explicit back title is taken
  with each of these two current titles.

## Entries without a compile probe

- Later than the pinned iOS 26.2: `barContainerBehavior`, `titleAlignment` with `TitleAlignment`, `verticalBarCompressionBehavior`,
  `navigationBarMinimization`, and the conformances of the bar to `CLBodyIdentifiable` and `CMBodyIdentifiable`. None is declared.
- Not on iOS: the conformances to `NSTouchBarProvider`.

The conformances that share `compile_protocols_UINavigationController` and `compile_protocols_UINavigationBar` are to protocols the target does
not declare, so these two fail there, as do the compile probes listed in the next section.

## Compile probes waiting for missing types

- `compile_UINavigationBar_delegate`, `compile_protocols_UINavigationBar`, `compile_protocols_UINavigationController`: missing protocols.
- `compile_UINavigationController_toolbar`, `compile_UINavigationController_barHideOnSwipeGestureRecognizer`: `UIToolbar` and `UIPanGestureRecognizer`.
- `compile_UINavigationItem_backAction`: `UIAction`.
- `compile_UINavigationItem_additionalOverflowItems`: `UIDeferredMenuElement`.
- `compile_UINavigationItem_overflowPresentationSource`: `UIPopoverPresentationControllerSourceItem`.
- `compile_UINavigationItem_titleMenuProvider`: `UIMenuElement` and `UIMenu`.
- `compile_UINavigationItem_documentProperties`: `UIDocumentProperties`.
- `compile_UINavigationItem_renameDelegate`: `UINavigationItemRenameDelegate`.
- `compile_UINavigationItem_searchController`: `UISearchController`.

These twelve stay failing in this item: the types are not declared here.

## Public conformance

With the back indicator's views the public judge reports 348/360 PASS: `snapshot_pushed_back` passes, and the twelve compile probes
named above remain. The paragraphs below record the earlier results.

After declaring the seven bar types, `make build` completed with zero errors and warnings. The public navigation judge reported
347/360 PASS and 13 FAIL. All 39 new compile probes and the 31 previously failing compile probes for the newly declared types pass.
The remaining failures are the twelve compile probes named above and `snapshot_pushed_back`, all waiting for missing types.
None of those thirteen is listed in `conformance/PASSING.txt`. The completed transition, scroll-subview, back-title replacement
and other supported behavior probes pass.

The earlier landing rejection used the earlier public result of 277/321 PASS and 44 FAIL. The new public result is ready for
the landing judge's pass-rate comparison.

The separate `UIKit/SystemFont` judge reported 122/137 PASS and 15 FAIL: the two navigation probes in the table above, and thirteen that
`docs/known-gaps/UIKit/SystemFont.md` lists and that have nothing to do with the bar.
