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
- `present_then_dismiss_animated`: its golden stops inside the animated dismissal, a state the target does not have, since it ends
  the animation at once.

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
- All member probes of the absent nested types `Transition`, `ViewLoading`
  and `ShowDetailTargetDidChangeMessage`, and their type and conformance
  probes (including the nested zoom option and provider context types).

## Entries without a compile probe

- Not on iOS by their pages, recorded with `availability.iOS` null: `ornaments`, the interface style and container background members of
  tvOS and visionOS, the Touch Bar members, the direct touch members, `tabBarObservedScrollView`, `blurOverFullScreen`, and the
  conformance to `NSTouchBarProvider`.
- Later than the pinned iOS 26.2: `arrangementViewController`, the vertical bar members, the scene accessory members.
- Deprecated on iOS.

## Without a documentation page

- The raw values of `UIModalPresentationStyle` and the encoded form of `UIEdgeInsets` are on no page read. The public oracle answers are in the memo (P1, E3).

## Unresolved target diagnostics

- `add_child_order`, `style_raw_domain` and `edge_codable` gave a build error with no located compiler error while
  `UIEdgeInsets` and `UIModalPresentationStyle` were not `@frozen` (ADR-0262, second amendment). Both are now; the judge has not run since.
- `edge_values`: the isolated run crashes in ProbeKit while recording
  the `values` array of CGFloat values. The probe now records those same
  components as Double values, awaiting the oracle and target judges.
- The area run reached the judge's 200-build limit with 110 of 281
  probes classified as not compiling. The judge did not print their
  individual names, so the remaining failures have not been classified.
