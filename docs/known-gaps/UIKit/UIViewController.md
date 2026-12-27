<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIViewController

What the area leaves out. The memo is `docs/spec/UIKit/UIViewController.md`. `api-docs/UIKit.json` lists every member of the page
https://developer.apple.com/documentation/uikit/uiviewcontroller and of
https://developer.apple.com/documentation/uikit/uiviewcontroller-deprecated-symbols, with the nested types, read on 2026-12-19.
An entry named here has no specified behavior: it is inventory.

## Transitions

- Intermediate states, timing and curves of an animated presentation or dismissal. The target ends it at once on the virtual clock.
- `modalTransitionStyle` with `UIModalTransitionStyle`, `preferredTransition` with `UIViewController.Transition` and its zoom types,
  `transitioningDelegate`, `transitionCoordinator`, and `custom` presentations.
- `transition(from:to:duration:options:animations:completion:)` between children.
- `providesPresentationContextTransitionStyle`, `restoresFocusAfterTransition`.
- Interactive dismissal of a sheet.
- How long the animated dismissal after an animated presentation takes: see the next section.

## Probes that may fail on the target

Two kinds of probe stay unchanged with their goldens. "Target" below is what the implementer's last run of the area's probes
reported (see "Target diagnostics"); a later judge's output replaces it.

1. An animated dismissal requested directly after an animated presentation: `present_then_dismiss_animated`. It is kept
   because the oracle cannot show the end of the sequence within the probe's time limit: the bound is already at 0.94 seconds.
   The order of the callbacks to the end is recorded by an app making the same calls (`Tests/PresentThenDismissApp`), and the
   target logs the same. What fails is the timing.
   - Probe on the oracle: the log ends at A `viewIsAppearing` of the dismissal, and `completed` and `clear` are false.
   - Target: the probe fails. The target ends both animations at once, so `completed` and `clear` are true and its log has 22
     events rather than the probe's 19. How long the transitions take is not specified (see "Transitions").
   - `present_animated_then_dismiss_immediate` and `present_immediate_then_dismiss_animated`, each with one animated call, have
     complete goldens and pass.
2. Non-finite insets or frames: the twelve `additional_{top,left,bottom,right}_{nan,positive_infinity,negative_infinity}` probes.
   No public probe gives a window or a view a non-finite frame.
   - Oracle: the edge is stored as assigned, and the same edge of the root's safe area has the same non-finite value, at once and after layout (I4).
   - Target: all twelve pass. For a non-finite frame neither side is recorded.

## Open, not verified against the oracle

The probe set of `UIKit/UIViewControllerWindowInsets` is closed (PROMPT.md §7.6), so these have no probe and no golden. The
safe-area points are about `UIView.safeAreaInsets` of the root and the window, with both frames and bounds recorded; for them
the target follows the rule under I2 of the memo, which no recording confirms at these inputs.

1. Fractional sizes at width 300, x 40, y 100: heights 479.25, 479.5 and 479.75 (the root's top threshold) and 774.25 and 774.5
   (the window's top change at the bottom of the screen).
2. Short windows over the top strip at width 300, x 40: initial y 0, 20 and 40 with heights 40, 100, 200, 400 and 479, each
   moved to y 300 without resizing and then resized by 1 point there. It is open whether an origin-only move keeps the root's
   insets at these sizes and what the resize gives.
3. Windows reaching past the bottom of the screen at width 300, x 40: y 700 and 800 with heights 40, 200, 300, 479 and 480,
   and y 500 with heights 479, 480 and 600.
4. The root's height threshold at other widths: widths 100 and 402, y 100, heights 479 and 480.

## The status bar in screenshots

The picture of the screen draws a status bar and a home indicator (`docs/spec/NashiHost/SessionRequests.md`). Each is left
out where the app hides it (`prefersStatusBarHidden`, `childForStatusBarHidden`, `prefersHomeIndicatorAutoHidden`,
`childForHomeIndicatorAutoHidden`, SwiftUI's `statusBarHidden(_:)` and `persistentSystemOverlays(_:)`). The time and the
marks are black or white by the pixels under them, by a rule held against the simulator's recordings
(`docs/spec/NashiHost/SessionRequests.md`); under a navigation bar they, and always the home indicator, follow the
window's effective style.

No app can ask for a look: `preferredStatusBarStyle`, `childForStatusBarStyle`, `modalPresentationCapturesStatusBarAppearance`
and `preferredStatusBarUpdateAnimation` are not implemented, `setNeedsStatusBarAppearanceUpdate()` has nothing to update,
and the `Info.plist` keys of the status bar are not read.

- Between lumas 0.4 and 0.7 the ink is the last picture's. Nashi looks at the content when it draws a picture
  (a screenshot or a live stream), the simulator continually, so content that passed beyond a bound between two
  pictures is not remembered.
- The two bounds are not recorded more closely than the memo states.
- The picture is the key window's alone, so under a smaller key window the ink follows what that window holds of
  each rectangle, not what lies behind it on the screen, and stays where it holds nothing of it.
- A navigation controller below a tab bar controller, or inside SwiftUI's `NavigationStack`, is not asked: the ink
  follows the content. Neither is recorded.
- The simulator's pictures hold no home indicator, so whether it follows the content is unknown.

The time of a locale whose digits or other characters the system faces lack (`ar_EG`, `bn_BD`, `fa_IR` and `th_TH` among
such locales) shows in Latin digits without the locale's other characters.

## Dimmed tint

The rule is in the memo under "Tint behind a sheet". The target dims only for a sheet that the window's root controller
presents, when the sheet enters the window, and restores when it leaves. Not observed, and left as before: a sheet over a
sheet (the lower sheet keeps its tint), views the app adds to the window itself, the timing within an animated
transition, and tints that differ in red from green and blue (red, green and a mixed color under a sheet would settle the
weights). The dark appearance of a dynamic tint behind a sheet is not observed: the target dims the variant for every other
style and answers the dark one undimmed, as without a sheet. A static tint, the view default among them, has one variant
and is dimmed for every style. `UIView.tintAdjustmentMode` stays unimplemented.

## Adaptivity

- `UIModalPresentationStyle` is a structure with constants on the target (memo, "Declarations"), so a `switch` that lists every case
  without a `default` does not compile there.
- The presentation styles `popover` and `custom`, `currentContext` and `overCurrentContext` from below a controller that defines a context, and the search for a presentation context.
- `presentationController`, `activePresentationController`, `sheetPresentationController`, `popoverPresentationController` and the
  adaptive delegate.
- The private views around a sheet are a gap (S1 of the memo, `sheet_structure`). The oracle records a sheet wrapper with a
  gray tint of alpha 0.8 and an additional UIView child in its second child. The target snapshot has its default blue tint
  of alpha 1 and lacks that additional child.
- `viewWillTransition(to:with:)` and `willTransition(to:with:)`, which the class has from `UIContentContainer`, and the requirements of
  `UITraitEnvironment` and `UITraitChangeObservable`. They belong to those protocols and have no entries.
- `updateTraitsIfNeeded()`, `overrideUserInterfaceStyle`, `setOverrideTraitCollection(_:forChild:)`,
  `overrideTraitCollection(forChild:)`.
- Rotation: supported, preferred and locked orientations and the deprecated rotation members.
- `preferredContentSize`, `show(_:sender:)`, `showDetailViewController(_:sender:)`, `targetViewController(forAction:sender:)`, the
  notification and message about the detail target, and the two split view members.

## Restoration and archiving

- `restorationIdentifier`, `restorationClass`, `encodeRestorableState(with:)`, `decodeRestorableState(with:)`,
  `applicationFinishedRestoringState()`, `UIStateRestoring`.
- `init(coder:)`, `encode(with:)`, a nib file, a storyboard, segues and unwinding.

## Other members without specified behavior

- `navigationController` and `navigationItem` belong to `docs/spec/UIKit/UINavigationController.md`.
- Containers to come: the toolbar members, `hidesBottomBarWhenPushed`, `tabBarController`,
  `tabBarItem`, `tab`, `splitViewController`, `editButtonItem`, `isEditing`, `setEditing(_:animated:)`, the content scroll view members.
- Layout: the two margin members and their callback, `edgesForExtendedLayout`, `extendedLayoutIncludesOpaqueBars`,
  `updateViewConstraints()`, the property update pass. The safe area of `UIView` is in scope only as numbers: `safeAreaLayoutGuide`,
  `insetsLayoutMarginsFromSafeArea` and the margins are not.
- The status bar (see "The status bar in screenshots"), the home indicator, system gestures, pointer lock, focus, key commands, memory warnings, missing content,
  extensions, scene accessories, interaction tracking, `ViewLoading`.
- The responder chain beyond `next`, which `docs/spec/UIKit/TouchEvents.md` specifies.
- The conformances to UIKit's protocols. The existing Foundation declaration of
  `NSExtensionRequestHandling` is adopted.

## Entries without a declaration on the target

Their types are not in the module, so their compile probes fail there: `UIStoryboard` and the segue types,
`NSDirectionalEdgeInsets`, `NSDirectionalRectEdge`, `UIRectEdge`, the interface orientation types, `UIModalTransitionStyle`, the
transitioning protocols, the presentation controllers, `UISplitViewController`,
`UITabBarController`, `UITab`, `UITabBarItem`, `UIContentConfiguration`,
`UIContentUnavailableConfigurationState`, `UIUserInterfaceStyle`, the status bar types, `UIKeyCommand`,
`UIViewControllerRestoration`. The nested types `Transition`, `ViewLoading` and `ShowDetailTargetDidChangeMessage` are not declared either.
`UIBarButtonItem` is declared by `UIKit/UIBarButtonItem` (`docs/spec/UIKit/UIBarButtonItem.md`); the members that
name it, `toolbarItems`, `setToolbarItems(_:animated:)` and `editButtonItem`, are not declared yet.

The compile probes waiting for these types are named below (the
`compile_UIViewController_` prefix is shared):

- Presentation types: `activePresentationController`, `presentationController`,
  `sheetPresentationController`, `popoverPresentationController`,
  `modalTransitionStyle`, `transitioningDelegate`, `transitionCoordinator`,
  `preferredTransition`.
- Container types: `splitViewController`, `collapseSecondaryViewController_for`,
  `separateSecondaryViewController_for`, `tabBarController`, `tabBarItem`, `tab`,
  `toolbarItems`, `setToolbarItems_animated`, `editButtonItem`.
- Layout, traits and orientation types: `edgesForExtendedLayout`,
  `systemMinimumLayoutMargins`, `preferredInterfaceOrientationForPresentation`,
  `supportedInterfaceOrientations`,
  `overrideUserInterfaceStyle`, `preferredScreenEdgesDeferringSystemGestures`,
  `preferredStatusBarStyle`, `preferredStatusBarUpdateAnimation`,
  `contentScrollView_for`, `setContentScrollView_for`.
- Storyboard, restoration and configuration types: `storyboard`,
  `prepare_for_sender`, `unwind_for_towards`,
  `allowedChildrenForUnwinding_from`, `childContaining`,
  `restorationClass`, `contentUnavailableConfiguration`,
  `contentUnavailableConfigurationState`,
  `updateContentUnavailableConfiguration_using`, `addKeyCommand`,
  `removeKeyCommand`.
- Protocols: `conforms_UIActivityItemsConfigurationProviding`,
  `conforms_UIAppearanceContainer`, `conforms_UIContentContainer`,
  `conforms_UIFocusEnvironment`, `conforms_UIPasteConfigurationSupporting`,
  `conforms_UIResponderStandardEditActions`, `conforms_UIStateRestoring`,
  `conforms_UITraitChangeObservable`, `conforms_UITraitEnvironment`,
  `conforms_UIUserActivityRestoring`.
- Nested types: `ShowDetailTargetDidChangeMessage_conforms_NotificationCenter_MainActorMessage`,
  `ShowDetailTargetDidChangeMessage_init_viewController`, `ShowDetailTargetDidChangeMessage_viewController`,
  `Transition_ZoomOptions_AlignmentRectContext_sourceView`, `Transition_ZoomOptions_AlignmentRectContext_zoomedViewController`,
  `Transition_ZoomOptions_InteractionContext_location`, `Transition_ZoomOptions_InteractionContext_velocity`,
  `Transition_ZoomOptions_InteractionContext_willBegin`, `Transition_ZoomOptions_alignmentRectProvider`,
  `Transition_ZoomOptions_conforms_NSCopying`, `Transition_ZoomOptions_dimmingColor`,
  `Transition_ZoomOptions_dimmingVisualEffect`, `Transition_ZoomOptions_interactiveDismissShouldBegin`,
  `Transition_ZoomSourceViewProviderContext_sourceViewController`, `Transition_ZoomSourceViewProviderContext_zoomedViewController`,
  `Transition_coverVertical`, `Transition_crossDissolve`, `Transition_flipHorizontal`,
  `Transition_partialCurl`, `Transition_zoom_options_sourceBarButtonItemProvider`,
  `Transition_zoom_options_sourceViewProvider`, `ViewLoading_init`, `ViewLoading_init_wrappedValue`.
- The `compile_conformances_UIViewController_` and `compile_type_UIViewController_`
  prefixes both apply to these missing types: `ShowDetailTargetDidChangeMessage`,
  `Transition`, `Transition_ZoomOptions`, `Transition_ZoomOptions_AlignmentRectContext`,
  `Transition_ZoomOptions_InteractionContext`, `Transition_ZoomSourceViewProviderContext`.
  `compile_type_UIViewController_ViewLoading` also waits for its type.

## Entries without a compile probe

- Not on iOS by their pages, recorded with `availability.iOS` null: `ornaments`, the interface style and container background members of
  tvOS and visionOS, the Touch Bar members, the direct touch members, `tabBarObservedScrollView`, `blurOverFullScreen`, and the
  conformance to `NSTouchBarProvider`.
- Later than the pinned iOS 26.2: `arrangementViewController`, the vertical bar members, the scene accessory members.
- Deprecated on iOS.

## Without a documentation page

- The raw values of `UIModalPresentationStyle` are on no page read. The public oracle answers are in the memo (P1).

## Probes of a type another area owns

All nine retained compile probes of `UIEdgeInsets` pass against the C structure of `UIKit/UIScrollView`:
`compile_type_UIEdgeInsets`, `compile_conformances_UIEdgeInsets`, `compile_UIEdgeInsets_init`,
`compile_UIEdgeInsets_init_top_left_bottom_right`, `compile_UIEdgeInsets_zero`, `compile_UIEdgeInsets_top`,
`compile_UIEdgeInsets_left`, `compile_UIEdgeInsets_bottom` and `compile_UIEdgeInsets_right`.

## Target diagnostics

The latest `make conform FILTER=UIKit/UIViewController` reports 305/392 passing. The 87 failures are 85 of the missing-type
and protocol compile probes listed above, `present_then_dismiss_animated`, and `sheet_structure`. No other probe fails.

- `compile_UIWindow_frame`, `compile_UIViewController_setContentScrollView`, `compile_immutable_values`,
  `compile_immutable_value_fields`, `edge_codable`, `edge_mutation` and `edge_values` pass.
- All safe-area and root geometry probes pass, including `root_safe_area` (62, 0, 34, 0 for the root and the window),
  all retained window-frame sweeps and all twelve non-finite additional-insets probes.
- All `safe_area_after_*`, `safe_area_transform_then_*` and `safe_area_anchor_then_*` probes pass.
- All containment, appearance, rapid-root replacement, manual-subtree and reentrant presentation and dismissal
  probes pass except the immediate pair of animated calls named above. The three A10 visible-container probes with forwarding disabled pass. All five A18 probes of child attachment
  during initial appearance pass, as do all three A19 probes of interrupted child appearances, all six A20 view-only interruption
  probes, all four A21–A22 probes of nested and wrapped child appearances, all five A23 settled child exchange, move and sibling-order probes,
  and all ten P24 probes of competing presentations,
  root replacement during loading and detachment after a presentation is queued.
- All four `UIKitAppLaunchTests` pass, including the regression test of reentrant root replacement, child attachment and presentation
  loading. All five `UIKitPublicSymbolTests` pass.
- The earlier AppLaunch regression run reported 102/111 passing, with the nine failures already named in
  `docs/known-gaps/UIKit/AppLaunch.md`. The landing judges verify the affected modules again.
- Review finding open, not verified against the oracle: `docs/spec/UIKit/UIViewController.md`:295: UIView.safeAreaInsets of the root and the window, as first shown without a later move or resize, for a window of height below 480 whose top lies in the top strip (width 300, x 40, y 0, 20 and 40, heights 40 to 479).
- Review finding open, not verified against the oracle: `api-docs/UIKit.json`: `UIViewController.traitCollection`
  (https://developer.apple.com/documentation/uikit/uitraitenvironment/traitcollection) has no entry and no declaration,
  since the entry needs a compile probe. Unobserved: `userInterfaceStyle` of a controller whose view is in a window,
  under the device's style and under `view.overrideUserInterfaceStyle = .dark`.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIKit+EnvironmentActions.swift`:9: `UIViewController.traitCollection.userInterfaceStyle` when only the controller's view has `overrideUserInterfaceStyle = .dark` on a light device.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIKit+EnvironmentActions.swift`:11: `UIViewController.traitCollection` read before the controller's view is loaded: the target ends in `nashiUnimplemented`.
- Review finding open, not verified against the oracle: `Sources/UIKit/SystemChrome.swift`:99: The status bar's ink when a sheet, or a dark view, lies over a navigation controller that shows its bar and does not replace it as the deciding view controller: Nashi keeps the appearance's ink whatever the pixels under the time and the marks are.
