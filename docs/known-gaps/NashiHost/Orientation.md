<!-- SPDX-License-Identifier: Apache-2.0 -->
# NashiHost/Orientation

Open, not verified against the oracle:

- `statusBarManager.isStatusBarHidden` in portrait under a container: a `UINavigationController` whose top
  controller returns `prefersStatusBarHidden` true, with the bar shown and hidden, and a plain parent whose child
  returns true without the parent overriding `childForStatusBarHidden`. It needs new probes.
- The order of a turn's calls, the coordinator's blocks and `viewSafeAreaInsetsDidChange`.
- A delegate that overrides the supported orientations is observed only by the launch log of
  `Tests/OrientationApp`, not by a probe.
- Navigation containers and SwiftUI readers are probed in one landscape side only.
- The `localizedDescription` of the `requestGeometryUpdate` error where a mask mixes portrait with a landscape,
  names portrait upside down or is empty. The oracle records, against a supported portrait only, a request of
  landscape right and one of both landscapes. Not recorded: a request of `[.portrait, .landscapeRight]` against a
  controller supporting only `.landscapeLeft`, of `.landscapeLeft` against one supporting
  `[.portrait, .landscapeRight]`, of `.portraitUpsideDown` against `.portrait`, and of an empty mask. The target
  traps on these. It needs further recordings.

Not implemented (those declared trap with their name):

- A refused geometry request whose requested or supported mask names portrait beside a landscape, portrait upside
  down or nothing traps (see the open point above on the error's description).
- The app's own list of supported orientations in its `Info.plist` is not read; that is
  `NashiHost/ListedOrientations`. A session turns by the masks of the delegate and the view controllers only, so an
  app that lists fewer orientations and has no delegate method can still turn to all of them, without a trap.
- `UIViewController.prefersInterfaceOrientationLocked`, `setNeedsUpdateOfPrefersInterfaceOrientationLocked()`,
  `childForInterfaceOrientationLock`, `UIApplication.invalidInterfaceOrientationException`,
  `UIApplication.statusBarHidden` and the other deprecated status bar and orientation members.
- An app's override of `UIViewController.preferredInterfaceOrientationForPresentation` is not read, by a
  presentation or by any turn, without a trap: a full-screen controller that supports both landscapes and prefers
  landscape left is turned to landscape right.
- `UIViewController.willTransition(to:with:)`, the trait collection's transition: a turn does not call it.
- Every member of `UIViewControllerTransitionCoordinatorContext`, which is declared empty: `isAnimated`,
  `presentationStyle`, `initiallyInteractive`, `isInteractive`, `isInterruptible`, `isCancelled`,
  `transitionDuration`, `percentComplete`, `completionVelocity`, `completionCurve`, `viewController(forKey:)`,
  `view(forKey:)`, `containerView` and `targetTransform`.
- Of `UIViewControllerTransitionCoordinator`, all but the two `animate(alongsideTransition:)` forms:
  `animateAlongsideTransition(in:animation:completion:)`, `notifyWhenInteractionChanges(_:)` and
  `notifyWhenInteractionEnds(_:)`.
- `UIStatusBarManager.statusBarFrame` and `statusBarStyle`: only `isStatusBarHidden` is there.
- `UIInterfaceOrientation.isPortrait` and `isLandscape`; of a scene's geometry, all but `interfaceOrientation`;
  the geometry preferences of the Mac and of visionOS; the window scene delegate's
  `windowScene(_:didUpdate:interfaceOrientation:traitCollection:)` and `windowScene(_:didUpdateEffectiveGeometry:)`.
- The navigation and tab bar controller delegates' supported orientations, `UIDevice` and its orientation
  notifications, `traitCollectionDidChange` and registered trait observers on a turn, `UITraitCollection.current`
  in landscape.
- `UIView.autoresizingMask` with a flexible margin (traps); a mask only read from a loaded root view does not
  resize that view.
- The software keyboard in landscape (traps), portrait upside down (traps).
- The `INFOPLIST_KEY_UISupportedInterfaceOrientations` build settings of a project without the key in its plist.
- Review finding open, not verified against the oracle: `Sources/UIKit/InterfaceOrientation.swift`:85: The size `viewWillTransition(to:with:)` passes on a turn to a controller presented `.overFullScreen`, `.overCurrentContext` or `.custom`: the target passes the size it passes a sheet.
