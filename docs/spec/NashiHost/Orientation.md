<!-- SPDX-License-Identifier: Apache-2.0 -->
# NashiHost/Orientation

What a session does when an app turns its interface. The behavior is UIKit's and
SwiftUI's; the facts are what the oracle records for the probes of this area.
The pages below name the APIs under observation.

- https://developer.apple.com/documentation/uikit/uiinterfaceorientationmask
- https://developer.apple.com/documentation/uikit/uiinterfaceorientation
- https://developer.apple.com/documentation/uikit/uiviewcontroller/supportedinterfaceorientations
- https://developer.apple.com/documentation/uikit/uiviewcontroller/setneedsupdateofsupportedinterfaceorientations()
- https://developer.apple.com/documentation/uikit/uiwindowscene/requestgeometryupdate(_:errorhandler:)
- https://developer.apple.com/documentation/uikit/uiapplicationdelegate/application(_:supportedinterfaceorientationsfor:)
- https://developer.apple.com/documentation/swiftui/view/statusbarhidden(_:)
- https://developer.apple.com/documentation/swiftui/view/persistentsystemoverlays(_:)

## Probe host

The probes set no supported orientations for the host: its `Info.plist` lists
none and its application delegate does not override the question. Each probe
that shows a window records the application's mask for that window, so a golden
states what the host supported when the rest was recorded. If that mask holds no
landscape, the landscape probes do not observe a turn. A recording of these
probes on `item/NashiHost_Orientation` gave the mask 30 (every orientation).
The probes do not record the list itself: the private-text check refuses its key
in a source file.

The oracle's compiler treats the orientation list of iOS geometry preferences as optional.

Each such probe uses a window of its own and asks for portrait before it ends.
No probe depends on the recording of `Tests/OrientationApp`.

## Unspecified, settled by the goldens

- `UIInterfaceOrientationMask` bits are portrait 2, upside down 4, landscape right 8 and left 16, each the
  bit of its `UIInterfaceOrientation` raw value (`mask_raw_values`, `mask_set_relations`).
- With no list in `Info.plist` and no delegate method, the application's mask and every controller's default
  mask are 30, all orientations; a navigation controller does not take its top controller's
  (`default_supported_orientations`).
- A geometry request has not turned the interface when it returns, and has after a turn of the run loop
  (`request_landscape_right`, `request_landscape_left`). Of two allowed landscapes it takes landscape right,
  and it keeps the shown orientation when that is allowed (`request_either_landscape`,
  `request_all_while_portrait`, `request_shown_orientation`).
- A navigation controller's top controller, a controller presented as a sheet and a child do not decide what a
  request may turn to (`navigation_top_portrait_only`, `presented_portrait_only`, `child_portrait_only`).
- A refused request calls its handler before it returns, with `UISceneErrorDomain` 101
  (`request_refused_by_controller`).
- `setNeedsUpdateOfSupportedInterfaceOrientations()` turns, after it returns, an interface whose orientation
  stopped being supported (`update_drops_shown_portrait`, `update_drops_shown_landscape`).
- The default `preferredInterfaceOrientationForPresentation` in portrait is portrait, and
  `GeometryPreferences.iOS()` names no orientations (`preferred_presentation_orientation`).
- In either landscape the screen is 874 by 402 points, both size classes are compact, the status bar is hidden
  and the safe area of window and root view is 62 left and right, 20 below and nothing above; subviews get
  what of it they reach into (`landscape_right_insets`, `landscape_left_insets`, `landscape_subview_insets`).
- A navigation bar stands 24 points down and is 54 high, with no large title, in UIKit and SwiftUI
  (`landscape_navigation_bar`, `landscape_navigation_stack`, `landscape_reader_ignoring_edges`).
- On a turn the root and a child that fills it are told 874 by 402, and a presented sheet 414 by 394
  (`transition_size_per_controller`).
- In landscape a sheet, presented before the turn or after it, fills the window, 874 by 402, with the safe area
  62 left and right and 20 below, whatever size the turn told it (`transition_size_per_controller`).
- Hiding the status bar in portrait leaves the safe area unchanged, and so does hiding the system overlays
  (`status_bar_hidden_portrait`, `swiftui_status_bar_hidden`, `swiftui_system_overlays_hidden`).

## Recorded from `Tests/OrientationApp`

Launch log `Tests/OrientationApp.recorded-launch.json`.

- A geometry request asks neither delegate nor controller: it goes by what they last answered, even where the
  delegate's answer has changed since. A turn, a new root and
  `setNeedsUpdateOfSupportedInterfaceOrientations()` ask again.
- A root that another replaces is asked for its mask once more.
- The refused request's error has the localized description "None of the requested orientations are supported by
  the view controller. Requested: …; Supported: …", the same when the delegate is what refuses. It was recorded
  for a supported portrait and requests of landscape right and of both landscapes, listed as
  `landscapeLeft, landscapeRight`.

## The list of `Info.plist`

- The application's mask is the delegate's answer. Where the delegate gives none, it is what
  `UISupportedInterfaceOrientations` lists, and 30 for an app that lists none. The key and its values are in
  [PropertyListKeys.md](../nashi/PropertyListKeys.md), "Orientation".
- Of the variants of the key that fit the session's iPhone the first of `-iphoneos~iphone`, `~iphone`,
  `-iphoneos` and the plain key is read, and none for another device. This order is that of Apple's
  CoreFoundation, `_CopySortedOverridesForBaseKey` in
  https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/CoreFoundation/CFBundle_InfoPlist.c
  The order is not verified against the oracle.
- A first root controller is loaded into a listed orientation, so an app that lists no portrait starts in
  landscape, right where both landscapes are allowed (Nashi's own, not observed on the oracle).

## Documented

- The delegate's answer, else `Info.plist`, is the application's mask; it and the mask of the root controller, or
  of the topmost presented controller that fills the window, give what is supported.
  https://developer.apple.com/documentation/uikit/uiviewcontroller/supportedinterfaceorientations
- No common orientation raises `UIApplicationInvalidInterfaceOrientationException`; the target traps there.
  https://developer.apple.com/documentation/uikit/uiapplicationdelegate/application(_:supportedinterfaceorientationsfor:)
- A controller's default `viewWillTransition(to:with:)` passes the message on to its children and to what it
  presents. https://developer.apple.com/documentation/uikit/uicontentcontainer/viewwilltransition(to:with:)

## Nashi's own

- `nashi set orientation portrait|landscape` holds the device upright or in landscape right. The interface
  follows when it supports that, and otherwise stays; the next
  `setNeedsUpdateOfSupportedInterfaceOrientations()`, presentation or dismissal that allows it turns it.
- A turn is not animated: the coordinator's alongside blocks run in the new geometry, the completions on the next
  turn of the main queue.
- What the screenshot draws at the edges follows SessionRequests.md. The status bar is left out where it is
  hidden, the home indicator where the deciding controller or a view asks for that, and the device's black
  cutout stands on the side the top of the device is turned to.

## Not probed

- The refusal's description where a mask mixes portrait with a landscape, names portrait upside down or is empty
  (open, not verified against the oracle; the target traps). Requests that would settle it:
  `[.portrait, .landscapeRight]` against a controller supporting only `.landscapeLeft`, `.landscapeLeft` against
  one supporting `[.portrait, .landscapeRight]`, `.portraitUpsideDown` against `.portrait`, and an empty mask.
- The order of the calls of a turn, and `viewSafeAreaInsetsDidChange` and the coordinator's blocks in it.
- The size passed to a child that does not fill its parent: it is passed the parent's.
- A sheet's dimming, corners and drawing in landscape, where it fills the window.
- A navigation controller's or a container's part in the status bar: only `childForStatusBarHidden` is followed.
- Which of two views decides `statusBarHidden` or `persistentSystemOverlays`: one that hides wins.
- The preferred presentation orientation in landscape: it is the shown orientation.
- An app with its own `Info.plist` list, no probe having one (open, not verified against the oracle): whether its
  screen is already in landscape while the application launches, before it has a root controller (the target's is
  portrait until then), what the default masks of controllers and of `UIApplication` are under a list, and which
  variant of the key is read. The recordings that would settle these are in
  [the gaps file](../../known-gaps/NashiHost/Orientation.md).
- An empty list is taken as none. A value that is no list of names, or a name that is none of the four, traps.
- Portrait upside down, the keyboard in landscape, and scroll indicators in landscape.
- A change of the status bar's hiding does not lay out anything, as in portrait nothing moves.

## Holdout

Holdout probes observe behaviors that public probes also observe, with other
inputs.
