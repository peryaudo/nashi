<!-- SPDX-License-Identifier: Apache-2.0 -->
# NashiHost/Orientation

Open, not verified against the oracle:

- `statusBarManager.isStatusBarHidden` in portrait under a container: a `UINavigationController` whose top
  controller returns `prefersStatusBarHidden` true, with the bar shown and hidden, and a plain parent whose child
  returns true without the parent overriding `childForStatusBarHidden`. It needs new probes.
- The order of a turn's calls, the coordinator's blocks and `viewSafeAreaInsetsDidChange`.
- No probe has a host whose `Info.plist` lists orientations, so the list's part is not verified against the oracle.
  Recordings that would settle it:
  - In an app that lists only the two landscapes, with no delegate mask: `UIScreen.main.bounds`,
    `UIWindowScene.effectiveGeometry.interfaceOrientation`, `UIApplication.supportedInterfaceOrientations(for:)`
    and a plain controller's `supportedInterfaceOrientations`, in `didFinishLaunching` and again after the first
    window is shown. The launch orientation and the default masks under a list are unverified.
  - In an app whose plain `UISupportedInterfaceOrientations`, `~iphone` and `-iphoneos~iphone` variants each list
    a different set, with no delegate method: `UIApplication.supportedInterfaceOrientations(for:)`. The order of
    the variants is taken from CoreFoundation and not confirmed on the simulator.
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
- An `UISupportedInterfaceOrientations` value that is no list of names, or holds a name that is none of the four,
  traps with the key's name.
- `Bundle.infoDictionary` keeps the variants of a key as written; only the orientation list is chosen among them.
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
- The `INFOPLIST_KEY_UISupportedInterfaceOrientations` build settings, plain and by device, of a project without
  the key in its plist: such an app lists none, so a session turns it to any orientation, with the build's
  warning and no trap.
- Review finding open, not verified against the oracle: `Sources/UIKit/InterfaceOrientation.swift`:85: The size `viewWillTransition(to:with:)` passes on a turn to a controller presented `.overFullScreen`, `.overCurrentContext` or `.custom`: the target passes the size it passes a sheet.

## Turns that the simulator's app did not follow

Earlier scenarios of `Tests/RelaunchApp`, whose app answers all orientations to
`application(_:supportedInterfaceOrientationsFor:)`, turned the device to landscape and the simulator's window stayed
402 by 874 at that step and every later one. The target turns such an app (874 by 402), and `tools/app-scenario` makes
each turn as its step says, so those scenarios do not replay. Each is the `recorded-trees.json` of the commit named:

| Commit | App | The turn came |
|---|---|---|
| efca68bf46 | SwiftUI `App` | after a tap, a `relaunch` |
| 5b6a0ffc96 | SwiftUI `App` | right after the launch |
| 8d5e998350 | view hosted under a UIKit delegate | after a tap, a `relaunch` |
| 7b9d3d87ab | view hosted under a UIKit delegate | right after the launch |

`Tests/XcodeGenRecordingApp`, a UIKit app answering the same, turns after a permission alert was answered. In none of
the four had the running process been touched before the turn. Whether that is the cause is not known; an app recorded
turned before and after a first tap would tell.
