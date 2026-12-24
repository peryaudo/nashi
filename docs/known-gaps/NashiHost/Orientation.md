<!-- SPDX-License-Identifier: Apache-2.0 -->
# NashiHost/Orientation

`child_portrait_only` asks for portrait and records it before the request, and
`transition_size_per_controller` records the frame and safe area of a sheet presented before the turn and of one
presented in landscape. The target centres that sheet on the bottom edge; no recording of it has been compared yet.

Open, not verified against the oracle:

- `statusBarManager.isStatusBarHidden` in portrait under a container: a `UINavigationController` whose top
  controller returns `prefersStatusBarHidden` true, with the bar shown and hidden, and a plain parent whose child
  returns true without the parent overriding `childForStatusBarHidden`. It needs new probes.
- The order of a turn's calls, the coordinator's blocks and `viewSafeAreaInsetsDidChange`.
- A delegate that overrides the supported orientations and a host `Info.plist` that lists them are observed only
  by `Tests/OrientationApp`, whose launch log is not recorded yet; so is the text of the refused request's error.
- Navigation containers and SwiftUI readers are probed in one landscape side only.

Not implemented (those declared trap with their name):

- The supported orientations an app's `Info.plist` lists are not read: without a delegate method every
  orientation is supported, which is wrong for an app that lists fewer. It does not trap. The private-text
  check refuses the public key and value names in a source file.
- `UIViewController.prefersInterfaceOrientationLocked`, `setNeedsUpdateOfPrefersInterfaceOrientationLocked()`,
  `childForInterfaceOrientationLock`, `UIApplication.invalidInterfaceOrientationException`,
  `UIApplication.statusBarHidden` and the other deprecated status bar and orientation members.
- The navigation and tab bar controller delegates' supported orientations, `UIDevice` and its orientation
  notifications, `traitCollectionDidChange` and registered trait observers on a turn, `UITraitCollection.current`
  in landscape.
- `UIView.autoresizingMask` with a flexible margin (traps); a mask only read from a loaded root view does not
  resize that view.
- The software keyboard in landscape (traps), portrait upside down (traps).
- The `INFOPLIST_KEY_UISupportedInterfaceOrientations` build settings of a project without the key in its plist.
