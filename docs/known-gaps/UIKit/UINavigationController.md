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

- Not declared, for want of `UINavigationBarAppearance`: `standardAppearance`, `compactAppearance`, `scrollEdgeAppearance` and
  `compactScrollEdgeAppearance` of the bar and of the item.
- Trap: `isTranslucent`, `barTintColor`, `titleTextAttributes`, `largeTitleTextAttributes`, `backIndicatorImage`,
  `backIndicatorTransitionMaskImage`, `shadowImage`.
- Not declared, for want of `UIBarStyle`, `UIBarMetrics` and `UIBarPosition`: `barStyle`,
  `titleVerticalPositionAdjustment(for:)` and its setter, `backgroundImage(for:)` and `backgroundImage(for:barMetrics:)` with their setters.
- The glass look of the bar and its button, and the effect at the edge of scrolled content, are not drawn. The title and explicit back-title labels expose text, font and frames but do not rasterize glyphs. The back indicator is not drawn; its hit region and tap-to-pop behavior are implemented.
- `UIViewController.extendedLayoutIncludesOpaqueBars` traps and `edgesForExtendedLayout` is not declared; the content always extends under the bar.

## Items beyond title and back button

- Not declared, for want of `UIBarButtonItem`, `UIBarButtonItemGroup` or `UIAction`: `leftBarButtonItem`,
  `leftBarButtonItems`, `rightBarButtonItem`, `rightBarButtonItems` and their animated setters, `backBarButtonItem`, `backAction`,
  `centerItemGroups`, `leadingItemGroups`, `trailingItemGroups`, `pinnedTrailingGroup`, `searchBarPlacementBarButtonItem`. So the first
  source of D23 in the memo cannot be set.
- Trap: `attributedTitle`, `largeTitle`, the four subtitle strings, `titleView`, `subtitleView`, `largeSubtitleView`, `prompt`,
  `leftItemsSupplementBackButton`, `style`, `customizationIdentifier`.
- Search: `searchController` is not declared; `hidesSearchBarWhenScrolling`, the two placement properties and the two permissions trap.
- Not declared, for want of their types: `additionalOverflowItems`, `overflowPresentationSource`, `titleMenuProvider`, `documentProperties`,
  `renameDelegate`.

## Other members

- `UINavigationBar.delegate` is not declared: `UINavigationBarDelegate` refines `UIBarPositioningDelegate`, which the target lacks.
- The layout of a bar without a navigation controller. Only its item stack is specified.
- Mac: `currentNSToolbarSection` traps; `behavioralStyle` and `preferredBehavioralStyle` are not declared (`UIBehavioralStyle`).
- Archiving and nibs: each `init(coder:)`, `UINavigationItem.encode(with:)`, and `init(nibName:bundle:)` with a name.
- `barHideOnSwipeGestureRecognizer` is not declared (`UIPanGestureRecognizer`).
- `UINavigationItem()`: the page lists no initializer without a title, so the target declares none.
- The large title moving into the bar while content scrolls (D21 of the memo). Only the state at rest after showing is specified.
- Supported orientations, state restoration, and the presentation context.

## The label

`UILabel` is there for the title of the bar only. Its entry is under `UIKit/UILabel` with `membersTranscribed` false; `text` and `font` are the
members declared. `init(frame:)` and `init(coder:)` trap, so an app cannot make one. No backlog item owns the class on 2026-12-20.

## Structural snapshots

- `snapshot_pushed_back`: the oracle records the subtree of the back button, with two image views: one of 19 2/3 by 28 points under a hidden
  ancestor, and the visible one of 16 1/3 by 23 points inside the 44-by-44 button. The target has no `UIImageView` (`UIKit/UIImageViewOnTarget`)
  and does not draw the indicator, so the probe fails there.
- ProbeKit on the target does not record the text of a label in a snapshot. The titled and untitled-large probes therefore snapshot the
  content's subtree only, and the `value_*` and `labels_*` probes compare the labels as values. No other current golden of this area holds a
  label node.

## What the advance widths of the system font decide

The replacement face has other advance widths than the system font, so these are judged in `UIKit/SystemFont` by the probes named
`navigation_font_*` and may fail there. Widths are in points, as the goldens record them.

- Frames and measured widths of title and back labels: `navigation_font_labels_*`, `navigation_font_value_*`,
  `navigation_font_large_known_layout_*`, `navigation_font_back_unknown_layout_*`.
- Hit frame of a back button with a text: `navigation_font_hits_*`.
- The width at which a back title is taken or dropped: `navigation_font_fit_*`, `navigation_font_hits_fit_*`, `navigation_font_hits_wide_back`. With
  the 288 2/3-point button and the 34.47-point inline title the oracle drops the back title at a bar of 379 points and takes it at 380. The target
  applies the same rule to its own widths, so its boundary may lie elsewhere.

| Outside the tolerance | Oracle: text measured / label / side margin | Target |
|---|---|---|
| `navigation_font_labels_whitespace_only` | 29.063183 / 29.333333 / 186.333333 | 31.169434 / 31.333333 / 185.333333 |
| `navigation_font_value_root_untitled_large` | 7.105469 / 7.333333 / 16 leading, 378.666667 trailing | 9.446289 / 9.666667 / 16 leading, 376.333333 trailing |

The SystemFont judge reported the target's measured widths in both cases and the large label's rounded width. The other target
frame values in the table follow from the bar's three-pixel-per-point rounding and alignment rule. Both failures are due to glyph advances.

## Unfinished transitions

On the oracle an animated replacement, or an unanimated push made while an animated one runs, returns before the stack has reached its end:
the goldens of commit `db7445c7e9` give C, D, A, B at the return of the replacement by D, A, B, and A, B after the second of the mixed pushes.
The target ends each change at once and does not reproduce that state. `replace_animated` and `mixed_pushes_one_turn` record the settled state;
`push_animated` and `pop_animated` also read the stack at the return, where the oracle already gives the new one. No current probe reads an
unfinished stack.

## Entries without a compile probe

- Later than the pinned iOS 26.2: `barContainerBehavior`, `titleAlignment` with `TitleAlignment`, `verticalBarCompressionBehavior`,
  `navigationBarMinimization`, and the conformances of the bar to `CLBodyIdentifiable` and `CMBodyIdentifiable`. None is declared.
- Not on iOS: the conformances to `NSTouchBarProvider`.

The conformances that share `compile_protocols_UINavigationController` and `compile_protocols_UINavigationBar` are to protocols the target does
not declare, so these two fail there, as do the compile probes of the members called "not declared" above.

## Compile probes waiting for missing types

- `compile_UINavigationBar_barStyle`, `compile_UINavigationBar_backgroundImage_for`, `compile_UINavigationBar_backgroundImage_for_barMetrics`, `compile_UINavigationBar_setBackgroundImage_for`, `compile_UINavigationBar_setBackgroundImage_for_barMetrics`, `compile_UINavigationBar_titleVerticalPositionAdjustment_for`, `compile_UINavigationBar_setTitleVerticalPositionAdjustment_for`: bar style, position and metrics types.
- `compile_UINavigationBar_behavioralStyle`, `compile_UINavigationBar_preferredBehavioralStyle`: UIBehavioralStyle.
- `compile_UINavigationBar_delegate`, `compile_protocols_UINavigationBar`, `compile_protocols_UINavigationController`: missing protocols.
- `compile_UINavigationController_toolbar`, `compile_UINavigationController_barHideOnSwipeGestureRecognizer`: UIToolbar and UIPanGestureRecognizer.
- `compile_UINavigationBar_standardAppearance`, `compile_UINavigationBar_compactAppearance`, `compile_UINavigationBar_scrollEdgeAppearance`, `compile_UINavigationBar_compactScrollEdgeAppearance`, `compile_UINavigationItem_standardAppearance`, `compile_UINavigationItem_compactAppearance`, `compile_UINavigationItem_scrollEdgeAppearance`, `compile_UINavigationItem_compactScrollEdgeAppearance`: UINavigationBarAppearance.
- `compile_UINavigationItem_leftBarButtonItem`, `compile_UINavigationItem_leftBarButtonItems`, `compile_UINavigationItem_rightBarButtonItem`, `compile_UINavigationItem_rightBarButtonItems`, `compile_UINavigationItem_setLeftBarButton_animated`, `compile_UINavigationItem_setLeftBarButtonItems_animated`, `compile_UINavigationItem_setRightBarButton_animated`, `compile_UINavigationItem_setRightBarButtonItems_animated`, `compile_UINavigationItem_backBarButtonItem`, `compile_UINavigationItem_backAction`, `compile_UINavigationItem_centerItemGroups`, `compile_UINavigationItem_leadingItemGroups`, `compile_UINavigationItem_trailingItemGroups`, `compile_UINavigationItem_pinnedTrailingGroup`, `compile_UINavigationItem_searchBarPlacementBarButtonItem`, `compile_UINavigationItem_additionalOverflowItems`, `compile_UINavigationItem_overflowPresentationSource`, `compile_UINavigationItem_titleMenuProvider`, `compile_UINavigationItem_documentProperties`, `compile_UINavigationItem_renameDelegate`, `compile_UINavigationItem_searchController`: missing item, menu, action, document, search and delegate types.

## Public conformance

The latest navigation public judge reported 277/321 PASS and 44 FAIL. Every remaining failure waits for a missing type: the 43 compile probes named above and `snapshot_pushed_back` (UIImageView). The earlier `hits_wide_back` and `labels_embedded_newline` failures now pass with their revised public observations, and all of the completed transition and scroll-subview probes pass. The new `back_title_after_replacement` probe also passes.

After the landing judge rejected the UIKit/UINavigationController area on its pass-rate comparison, a separate public rerun
reported the same 277/321 PASS and 44 FAIL. The public failures remain the known gaps above. The landing output identifies no
regression of a previously passing probe or specific additional public behavior to correct.
The probe author's coverage diagnosis in the memo confirms that these permitted exclusions account for the rejection.
The planner must resolve the area-wide landing criterion for this scope before the item can land.

The separate `UIKit/SystemFont` judge reported 122/137 PASS and 15 FAIL: the two navigation probes in the table above, and thirteen that
`docs/known-gaps/UIKit/SystemFont.md` lists and that have nothing to do with the bar.
