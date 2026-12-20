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
- `present_then_dismiss_animated`: its refreshed golden still stops inside the animated dismissal, a state the target does not have,
  since it ends the animation at once. The completion-driven probe reached its 0.88-second bound on the oracle.
  The revised probe uses a completion-driven root setup and a 0.94-second
  dismissal bound. Companion probes exercise each animated leg with the
  other leg unanimated. A completed pair with both animations enabled
  remains unverified within the probe time limit.

## Adaptivity

- `UIModalPresentationStyle` is a structure with constants on the target (memo, "Declarations"), so a `switch` that lists every case
  without a `default` does not compile there.
- The presentation styles `currentContext`, `overCurrentContext`, `popover` and `custom`, and the search for a presentation context.
- `presentationController`, `activePresentationController`, `sheetPresentationController`, `popoverPresentationController` and the
  adaptive delegate.
- The private views around a sheet are a gap (S1 of the memo, `sheet_structure`).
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

- Containers to come: `navigationController`, `navigationItem`, the toolbar members, `hidesBottomBarWhenPushed`, `tabBarController`,
  `tabBarItem`, `tab`, `splitViewController`, `editButtonItem`, `isEditing`, `setEditing(_:animated:)`, the content scroll view members.
- Layout: the two margin members and their callback, `edgesForExtendedLayout`, `extendedLayoutIncludesOpaqueBars`,
  `updateViewConstraints()`, the property update pass. The safe area of `UIView` is in scope only as numbers: `safeAreaLayoutGuide`,
  `insetsLayoutMarginsFromSafeArea` and the margins are not.
- The status bar, the home indicator, system gestures, pointer lock, focus, key commands, memory warnings, missing content,
  extensions, scene accessories, interaction tracking, `ViewLoading`.
- The responder chain: `UIResponder` has no members in the module yet.
- The conformances to UIKit's protocols. The existing Foundation declaration of
  `NSExtensionRequestHandling` is adopted.
- `UIEdgeInsetsEqualToEdgeInsets(_:_:)` (deprecated), `CGRect.inset(by:)`, and the two string conversions of `NSCoder`, which the page
  https://developer.apple.com/documentation/uikit/uiedgeinsets names and which belong to other types.

## Entries without a declaration on the target

Their types are not in the module, so their compile probes fail there: `UIStoryboard` and the segue types,
`NSDirectionalEdgeInsets`, `NSDirectionalRectEdge`, `UIRectEdge`, the interface orientation types, `UIModalTransitionStyle`, the
transitioning protocols, the presentation controllers, `UISplitViewController`, `UINavigationController`, `UINavigationItem`,
`UITabBarController`, `UITab`, `UITabBarItem`, `UIBarButtonItem`, `UIScrollView`, `UIContentConfiguration`,
`UIContentUnavailableConfigurationState`, `UIUserInterfaceStyle`, `UITraitOverrides`, the status bar types, `UIKeyCommand`,
`UIViewControllerRestoration`. The nested types `Transition`, `ViewLoading` and `ShowDetailTargetDidChangeMessage` are not declared either.

The compile probes waiting for these types are named below (the
`compile_UIViewController_` prefix is shared):

- Presentation types: `activePresentationController`, `presentationController`,
  `sheetPresentationController`, `popoverPresentationController`,
  `modalTransitionStyle`, `transitioningDelegate`, `transitionCoordinator`,
  `preferredTransition`.
- Container types: `navigationController`, `navigationItem`,
  `splitViewController`, `collapseSecondaryViewController_for`,
  `separateSecondaryViewController_for`, `tabBarController`, `tabBarItem`, `tab`,
  `toolbarItems`, `setToolbarItems_animated`, `editButtonItem`.
- Layout, traits and orientation types: `edgesForExtendedLayout`,
  `systemMinimumLayoutMargins`, `preferredInterfaceOrientationForPresentation`,
  `supportedInterfaceOrientations`, `traitOverrides`,
  `overrideUserInterfaceStyle`, `preferredScreenEdgesDeferringSystemGestures`,
  `preferredStatusBarStyle`, `preferredStatusBarUpdateAnimation`,
  `contentScrollView_for`, `setContentScrollView`, `setContentScrollView_for`.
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

- The raw values of `UIModalPresentationStyle` and the encoded form of `UIEdgeInsets` are on no page read. The public oracle answers are in the memo (P1, E3).

## Target diagnostics

- After freezing `UIEdgeInsets` and `UIModalPresentationStyle`, `add_child_order`,
  `style_raw_domain`, `edge_codable`, `edge_values` and `compile_immutable_values`
  pass. The full area run builds in two attempts and reports 88 compile failures,
  all in the groups of missing types listed above. The 19 recorder crashes are resolved,
  and all twelve probes of nonfinite additional insets pass. After the layout fixes,
  the judge reports 205/298 passing. The 93 failures consist of the 88 missing-type
  compile probes, `present_then_dismiss_animated`, `sheet_structure`, and the three
  window inset probes below.
- `window_below_top`, `window_horizontal_overlap`, and `window_vertical_overlap` expose an unsettled vertical rule for the root's
  top inset. The new oracle records a transition between heights 400 and 600 at y 100, and an unexpected window top inset at height 790.
  The revised geometry probe and the integer-height sweeps await oracle answers.
  See the memo under Not probed.
