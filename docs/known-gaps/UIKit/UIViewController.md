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
- An animated dismissal directly after an animated presentation: see the next section.

## Probes that may fail on the target

Three kinds of probe stay unchanged with their goldens, may fail on the target, and get no further probes in this area. The
backlog item `UIKit/UIViewControllerWindowInsets` takes up the first two. "Target" below is what the implementer's last run of the
area's probes reported (see "Target diagnostics"); a later judge's output replaces it.

1. An animated dismissal requested directly after an animated presentation: `present_then_dismiss_animated`.
   - Oracle: the whole presentation with its completion, then B `viewWillDisappear`, A `viewWillAppear`, A `viewIsAppearing`, where
     the log ends. `completed` and `clear` are false: the dismissal was not over when the probe's 0.94-second bound was reached.
     With the root's setup the run-loop time is 0.97 seconds, so the one second a probe may last leaves no room for a longer wait.
   - Target: the probe fails. The target ends both animations at once, so `completed` and `clear` are true and its log has 22 events
     rather than the oracle's 19. The order after that point with both calls animated is not verified by any golden.
   - `present_animated_then_dismiss_immediate` and `present_immediate_then_dismiss_animated`, each with one animated call, have
     complete goldens and are not of this kind: they have to pass.
2. The safe-area insets of a window whose frame is smaller than the screen or reaches beyond it: `window_below_top`,
   `window_above_bottom`, `window_middle`, `window_horizontal_overlap`, `window_vertical_overlap`, `window_top_origin_sweep`, the three
   `window_top_sweep_*`, the eight `window_height_sweep_*` and the eight `window_bottom_sweep_*` probes.
   - Oracle: the numbers under I2 of the memo. They are not the window's overlap with the screen's unsafe strips: the root keeps its insets when only
     the window's origin changes, and its top inset is 0 at height 479 and 62 at height 480.
   - Target: all of them pass. Between and beyond the measured frames its insets are not verified.
   - The insets of a window that fills the screen (`root_safe_area`: 62, 0, 34, 0) are not of this kind: they have to match.
3. Non-finite insets or frames: the twelve `additional_{top,left,bottom,right}_{nan,positive_infinity,negative_infinity}` probes.
   No public probe gives a window or a view a non-finite frame.
   - Oracle: the edge is stored as assigned, and the same edge of the root's safe area has the same non-finite value, at once and after layout (I4).
   - Target: all twelve pass. For a non-finite frame neither side is recorded.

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
- The presentation styles `currentContext`, `overCurrentContext`, `popover` and `custom`, and the search for a presentation context.
- `presentationController`, `activePresentationController`, `sheetPresentationController`, `popoverPresentationController` and the
  adaptive delegate.
- The private views around a sheet are a gap (S1 of the memo, `sheet_structure`). The oracle records a sheet wrapper with a
  gray tint of alpha 0.8 and an additional UIView child in its second child. The target snapshot has its default blue tint
  of alpha 1 and lacks that additional child.
- `viewWillTransition(to:with:)` and `willTransition(to:with:)`, which the class has from `UIContentContainer`, and the requirements of
  `UITraitEnvironment` and `UITraitChangeObservable`. They belong to those protocols and have no entries.
- `traitOverrides`, `updateTraitsIfNeeded()`, `overrideUserInterfaceStyle`, `setOverrideTraitCollection(_:forChild:)`,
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
- The status bar, the home indicator, system gestures, pointer lock, focus, key commands, memory warnings, missing content,
  extensions, scene accessories, interaction tracking, `ViewLoading`.
- The responder chain beyond `next`, which `docs/spec/UIKit/TouchEvents.md` specifies.
- The conformances to UIKit's protocols. The existing Foundation declaration of
  `NSExtensionRequestHandling` is adopted.

## Entries without a declaration on the target

Their types are not in the module, so their compile probes fail there: `UIStoryboard` and the segue types,
`NSDirectionalEdgeInsets`, `NSDirectionalRectEdge`, `UIRectEdge`, the interface orientation types, `UIModalTransitionStyle`, the
transitioning protocols, the presentation controllers, `UISplitViewController`,
`UITabBarController`, `UITab`, `UITabBarItem`, `UIContentConfiguration`,
`UIContentUnavailableConfigurationState`, `UIUserInterfaceStyle`, `UITraitOverrides`, the status bar types, `UIKeyCommand`,
`UIViewControllerRestoration`. The nested types `Transition`, `ViewLoading` and `ShowDetailTargetDidChangeMessage` are not declared either.
`UIBarButtonItem` is in the module as a name with a trapping initializer (`docs/known-gaps/UIKit/UINavigationController.md`); the members that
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
  `supportedInterfaceOrientations`, `traitOverrides`,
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

The latest `make conform FILTER=UIKit/UIViewController` reports 303/392 passing after matching the three
visible-container observations with forwarding disabled (A10), all five late child attachment observations (A18), all three
interrupted child appearances (A19), all six view-only interruptions (A20), all four nested and wrapped child appearances
(A21–A22), all five settled child exchange, move and sibling-order observations (A23), and all ten interrupted-presentation observations (P24). The 89 failures
are the 87 missing-type and protocol compile probes listed above, `present_then_dismiss_animated`, and
`sheet_structure`. No other probe fails.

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
