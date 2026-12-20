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
- The glass look of the bar and its button, and the effect at the edge of scrolled content, are not drawn.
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

The target's ProbeKit records no text and no accessibility of a node. `snapshot_after_pop`, `snapshot_root_titled_inline`, `snapshot_root_titled_large` and `snapshot_root_untitled_large` include label text fields. The public `snapshot_pushed_back` waits for `UIImageView`, which the target does not declare. The memo's N30 to N35 compare titles and button as values.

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

## Public behavior probes requiring follow-up

- `hits_short_back`, `hits_long_back`: explicit back-title hit width depends on the unavailable system font metrics and the bar's title padding. The follow-up probes in N35 record measured widths, font metrics and hit frames for additional title lengths and await oracle verification.
- `labels_back_default`, `labels_back_generic`, `labels_back_minimal`, `labels_back_title`, `labels_back_untitled`, `labels_composed`, `labels_custom_back_title`, `labels_large_to_inline`, `labels_root`, `labels_title_changes`: measured label widths differ with the target's substitute system face. No per-string widths are installed. Follow-up label probes record the font measurements and layout offsets independently.
- `snapshot_after_pop`, `snapshot_root_titled_inline`, `snapshot_root_titled_large`, `snapshot_root_untitled_large`: the target snapshot recorder omits label text and also uses the substitute font measurements. Separate public value probes cover these same label texts and layouts.
- `mixed_pushes_one_turn`, `pop_animated`, `push_animated`, `replace_animated`, `show_controller`: the earlier public oracle records transitions while animation is still running, whereas the target ends the transition at once. The repaired probes wait for appearance completion and need new oracle answers.
- `scroll_subview_1400_inline`, `scroll_subview_1400_large`, `scroll_subview_200_inline`, `scroll_subview_200_large`: the earlier setup assigned `UIView.autoresizingMask`, whose general setter is unimplemented. The repaired probes set the frame explicitly and need new oracle answers.
