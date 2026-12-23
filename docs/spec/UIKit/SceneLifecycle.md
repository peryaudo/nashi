<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/SceneLifecycle

Spec memo for the one window scene of an app that adopts scenes: how it is configured by the application
delegate, how its delegate is made, and the callbacks from the connection to the active state and out of it.
Statements under "Documented behavior" are own-words summaries of the cited pages. The public value probes have
oracle records. The launch sequence and one way out of the active state are recorded from apps of Nashi's own; see
"Recorded launch". What that leaves open is named in `docs/known-gaps/UIKit/SceneLifecycle.md`.

## Sources

Read 2026-12-19, one page at a time and more than one second apart, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`.

| Tag | Page |
|---|---|
| [configFor] | U/uiapplicationdelegate/application(_:configurationforconnecting:options:) |
| [will] [did] | U/uiapplicationdelegate/application(_:willfinishlaunchingwithoptions:), /application(_:didfinishlaunchingwithoptions:) |
| [appActive] | U/uiapplicationdelegate/applicationdidbecomeactive(_:) |
| [connected] | U/uiapplication/connectedscenes |
| [appNotes] | U/uiapplication/didbecomeactivenotification, /willresignactivenotification |
| [SceneDel] | U/uiscenedelegate |
| [connect] | U/uiscenedelegate/scene(_:willconnectto:options:) |
| [enterFg] | U/uiscenedelegate/scenewillenterforeground(_:) |
| [active] | U/uiscenedelegate/scenedidbecomeactive(_:) |
| [resign] | U/uiscenedelegate/scenewillresignactive(_:) |
| [WinDel] | U/uiwindowscenedelegate, /window |
| [Scene] | U/uiscene, /init(session:connectionoptions:), /session, /delegate |
| [state] | U/uiscene/activationstate-swift.property, U/uiscene/activationstate-swift.enum with its cases and /init(rawvalue:) |
| [notes] | U/uiscene/willconnectnotification, /willenterforegroundnotification, /didactivatenotification, /willdeactivatenotification |
| [connOpt] | U/uiscene/connectionoptions |
| [WinScene] | U/uiwindowscene, /windows, /keywindow, /screen |
| [config] | U/uisceneconfiguration, /init(name:sessionrole:), /init(name:), /init(), /name, /role, /sceneclass, /delegateclass, /storyboard |
| [session] | U/uiscenesession, /scene, /configuration, /persistentidentifier |
| [Role] | U/uiscenesession/role-swift.struct, /windowapplication |
| [winInit] [winScene] | U/uiwindow/init(windowscene:), U/uiwindow/windowscene |
| [next] | U/uiresponder/next |
| [manifest] | https://developer.apple.com/documentation/bundleresources/information-property-list/uiapplicationscenemanifest, and below it /uisceneconfigurations/uiwindowscenesessionroleapplication with the keys of one configuration |
| [seq] | U/about-the-app-launch-sequence |
| [respond] | U/responding-to-the-launch-of-your-app |
| [specify] | U/specifying-the-scenes-your-app-supports |
| [cycle] | U/managing-your-app-s-life-cycle |
| [toFg] [toBg] | U/preparing-your-ui-to-run-in-the-foreground, U/preparing-your-ui-to-run-in-the-background |
| [TN] | https://developer.apple.com/documentation/technotes/tn3187-migrating-to-the-uikit-scene-based-life-cycle |
| [raw] | https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property |

## Scope

- The entries of `api-docs/UIKit.json` whose `compileProbe` is under `UIKit/SceneLifecycle`. Each stands under the
  area of the type that owns it (ADR-0186, decision 2).
- The behavior, not the entries, of symbols whose entries are from `UIKit/FirstAppInventory`: `UIScene`,
  `UIScene.ConnectionOptions`, `UISceneConfiguration` with `init(name:sessionRole:)` and `delegateClass`, `UISceneSession`
  with `role`, its `Role`, `UISceneDelegate` and `UIWindowSceneDelegate`. `UIApplication.shared` has its entry and its
  probes from `UIKit/AppLaunch`; here it is the object that the scene's and the application delegate's callbacks see.
- One window scene with the role `windowApplication`, launched directly. Left out, and named in
  `docs/known-gaps/UIKit/SceneLifecycle.md`: several scenes, state restoration, URL contexts, the background, disconnection.
- The first app gives a configuration with `delegateClass` alone, and its delegate implements the two activation
  callbacks. Its window is made by SwiftUI, which is for `SwiftUI/AppScene`.

## Declarations

- All types here are isolated to the main actor except `UIScene.ActivationState` and `UISceneSession.Role`. The
  notification names are `nonisolated` [notes], [appNotes].
- `UIScene` inherits from `UIResponder`, `UIWindowScene` from `UIScene`. `UIScene.init(session:connectionOptions:)` is for
  subclasses to call; UIKit makes the objects [Scene].
- The requirements of the two scene delegate protocols and the new one of `UIApplicationDelegate` are optional. Their
  Objective-C selectors, as the pages give them: `application:configurationForConnectingSceneSession:options:`,
  `scene:willConnectToSession:options:`, `sceneWillEnterForeground:`, `sceneDidBecomeActive:`, `sceneWillResignActive:`.
- `UIWindow.windowScene` is weak on its page [winScene], and `UISceneSession.configuration` is marked as copying
  [session]. An unimplemented accessor cannot carry either mark; the implementation has to keep both meanings.
- `UIScene.ActivationState` is an enumeration made from an `Int` on its page [state]. It is declared here as a frozen
  structure with constants, the form that `UIApplication.State` and `UITouch.Phase` have in `Sources/UIKit`. `rawValue` has
  no page under the type; its entry cites [raw].
- `UIWindowScene.next` is the override that [next] describes; its entry cites that page.
- `UIScene.delegate` has no `weak` on its page, unlike `UIWindow.windowScene`. See Q8.
- `UISceneConfiguration` also has `init()` and, from iOS 27.0, `init(name:)`, which leave the role to the system [config].
  Neither is declared.

## Documented behavior

Configuration

- D1. An app adopts scenes by the dictionary `UIApplicationSceneManifest` in its Info.plist; its presence alone means that
  the application delegate no longer handles the transitions to and from the foreground [manifest]. The configurations can be
  listed there, the first for a role being the default one, or come from
  `application(_:configurationForConnecting:options:)` [manifest], [configFor], [specify].
- D2. UIKit calls that method shortly before it makes a scene. The session it passes holds the configuration read from the
  Info.plist, if there is one. The result says which scene class, delegate class and storyboard to use [configFor]. An app
  that does not implement it needs the data in the Info.plist.
  One configuration there is a dictionary that can hold `UISceneConfigurationName`, `UISceneClassName`,
  `UISceneDelegateClassName` and `UISceneStoryboardFile` [manifest]; the two classes are given by name.
- D3. A configuration made in code has the given name and role; the scene class, delegate class and storyboard are set
  afterwards [config]. `name` and `role` can only be read.
- D4. The scene class is `UIScene` or a subclass, for windows `UIWindowScene`. The delegate class conforms to
  `UIWindowSceneDelegate` when the scene class is `UIWindowScene`, otherwise to `UISceneDelegate` [config].
- D5. A configuration that the method returns is copied into the session's `configuration` [session].

Creation

- D6. UIKit makes the session, the scene, the connection options and the delegate, never the app [session], [Scene],
  [connOpt], [SceneDel], [WinDel]. The delegate is made from the class in the configuration and put into the scene's
  `delegate`, which the app may replace later [Scene].
- D7. The launch order: the application object and its delegate; the `will` method; the `did` method; then UIKit prepares a
  scene, and calls `scene(_:willConnectTo:options:)` [seq], [did]. The application's event loop runs before the first scene
  connects [respond]. So the `did` method has returned before `configurationForConnecting` is called, since that comes just
  before the scene is made (D2).
- D8. An app with scenes gets nil for the launch options in both launch methods [will], [did], [respond].
- D9. `willConnectNotification` is posted in addition to the connection callback, with the scene as its object
  [connect], [notes].
- D10. The window of an app without a storyboard is made by the scene's delegate: in the connection callback it makes a
  window for the scene, sets its root view controller and shows it [TN]. The `window` property of the delegate is the main
  window of the scene [WinDel].

Activation

- D11. A scene begins `unattached` and stays so until its connection is announced [state], [cycle]. It passes through
  `foregroundInactive` on the way to another state; `foregroundActive` means that it is on the screen and gets events [state].
- D12. `sceneWillEnterForeground(_:)` is called before the move to the foreground, for a newly connected scene as well, and
  is always followed by `sceneDidBecomeActive(_:)` [enterFg].
- D13. `sceneDidBecomeActive(_:)` is called after the scene's interface is loaded and before it is on the screen [active].
  [toFg] adds that the windows are shown, and the controllers told of their coming appearance, when the activation callback
  has returned. `UIKit/AppLaunch` found that in a running app `makeKeyAndVisible()` itself calls `viewWillAppear(_:)`
  (golden `UIKit/AppLaunch/appearance_key`); see Q17.
- D14. Notifications: `sceneDidBecomeActive(_:)` comes with `UIScene.didActivateNotification` and
  `UIApplication.didBecomeActiveNotification` [active]; `sceneWillResignActive(_:)` with `UIScene.willDeactivateNotification`
  and `UIApplication.willResignActiveNotification` [resign]; `sceneWillEnterForeground(_:)` with
  `UIScene.willEnterForegroundNotification` [notes]. The page of that last method names `didActivateNotification` too, which
  the notification's own page ties to the activation. The object of a scene notification is the scene [notes]. No page
  orders a scene callback against its notifications, nor the two notifications against each other.
- D15. In an app with scenes the application delegate does not get `applicationDidBecomeActive(_:)`, nor its counterparts
  for the other transitions [active], [resign], [enterFg]; `UIApplication.didBecomeActiveNotification` is posted all the
  same [appActive].
- D16. The application's state is the aggregate of the states of its scenes [did]. How it is formed is not said; with one
  scene it has to follow that scene.
- D17. `sceneWillResignActive(_:)` is called for a passing interruption, such as a system alert, and before the move to the
  background [resign], [toBg]. When an interruption by a system panel ends, the system makes the app active again [toBg],
  so `sceneDidBecomeActive(_:)` can come more than once.

Scenes and windows

- D18. `connectedScenes` holds the scenes in memory, in the foreground or not [connected].
- D19. `UIWindow(windowScene:)` makes a window of that scene, and the scene's `windows` then holds it [winInit]. Setting
  `windowScene` moves the window to another scene, nil takes it out [winScene].
- D20. A scene has at most one key window, `keyWindow`. `screen` is the screen that shows the scene [WinScene].
- D21. The chain of responders goes from the window to its window scene, and from that to the application [next].

## The order a scene-based launch has to have

This follows from D2, D6 to D9, D12 and D14. Entries of one step are not ordered against each other by the pages;
"Recorded launch" has the order and the states the oracle logged.

1. application delegate made
2. `application(_:willFinishLaunchingWithOptions:)`, options nil
3. `application(_:didFinishLaunchingWithOptions:)`, options nil
4. `application(_:configurationForConnecting:options:)`; `UIApplication.didFinishLaunchingNotification`
5. scene made; scene delegate made from `delegateClass`
6. `scene(_:willConnectTo:options:)`; `UIScene.willConnectNotification`
7. `sceneWillEnterForeground(_:)`; `UIScene.willEnterForegroundNotification`
8. `sceneDidBecomeActive(_:)`; `UIScene.didActivateNotification`; `UIApplication.didBecomeActiveNotification`

On an interruption: `sceneWillResignActive(_:)` with `UIScene.willDeactivateNotification` and
`UIApplication.willResignActiveNotification`, and step 8 again when it ends. Neither the launch nor the interruption calls
`applicationDidBecomeActive(_:)`.

The target has no system alert and no Home button, so nothing in a plain `nashi run` takes the active state away. The
callback has to be implemented as a transition inside UIKit that the host process or a unit test can ask for. That request
is not public API, and no probe calls it.

## Recorded launch

`Tests/LaunchSceneApp.recorded-launch.json` is the oracle's log of an app with a scene manifest that lists no
configuration, whose delegate returns one with a `delegateClass` alone, and whose scene delegate shows a window in the
connection callback. `Tests/LaunchResignApp.recorded-launch.json` is the same app, which then opens the Settings app.
`tools/app-launch-log` compares the target with the first. The second the target cannot run to its end, since
`UIApplication.openSettingsURLString` is unimplemented; `UIKitSceneLifecycleTests.testSceneLaunchAndInterruption` holds the
target's transition to what it records.

`app` is `applicationState`, `scene` the scene's `activationState`.

| Step | app | scene |
|---|---|---|
| delegate `init()`, `will`, `did` (options nil), `didFinishLaunchingNotification` | background | none connected |
| `configurationForConnecting`, scene delegate `init()` | background | none connected |
| `scene(_:willConnectTo:options:)`; the window's `loadView`, `viewDidLoad`, `viewWillAppear` | background | unattached, connected |
| `willConnectNotification` | background | unattached |
| `sceneWillEnterForeground(_:)`, `willEnterForegroundNotification` | background | unattached |
| `viewIsAppearing`, the two layout callbacks, `viewDidAppear` | inactive | foregroundInactive |
| `sceneDidBecomeActive(_:)`, `didActivateNotification` | inactive | foregroundActive |
| `UIApplication.didBecomeActiveNotification` | active | foregroundActive |

- `session.scene` is nil in the connection callback and in `willConnectNotification`, and is the scene from
  `sceneWillEnterForeground(_:)` on. `scene.delegate` and `connectedScenes` hold already in the connection callback.
- The session passed to `configurationForConnecting` has the application role and no name, scene class, delegate class or
  scene. The returned configuration's `delegateClass` is in `session.configuration` in the connection callback, and a nil
  `sceneClass` gives a `UIWindowScene`.
- `didActivateNotification` is not posted with `willEnterForegroundNotification`, although the page of
  `sceneWillEnterForeground(_:)` names it (D14). The simulator contradicts that statement.
- The simulator contradicts D13's second half: the controller's appearance is complete before `sceneDidBecomeActive(_:)`.
- The application's state follows the scene's later than D16 suggests, as the table shows.
- `applicationDidBecomeActive(_:)` is not called (D15).

On the way to Settings:

| Step | app | scene |
|---|---|---|
| `sceneWillResignActive(_:)`, `willDeactivateNotification` | active | foregroundActive |
| `UIApplication.willResignActiveNotification` | active | foregroundInactive |
| a second later | inactive | foregroundInactive |

The target has no system alert, no Home button and no other app, so nothing in a plain `nashi run` takes the active state
away. The transition is inside UIKit, for the host process or a unit test to ask for. That request is not public API.

## Unspecified: confirm with a probe

Each question names the answers a probe must tell apart.

In the probe host, values

- Q1. `UISceneConfiguration(name:sessionRole:)` with a name, with the empty string and with nil: `name`, `role`, and whether
  `sceneClass` and `delegateClass` are nil at first or already a class.
- Q2. Setting `delegateClass` and `sceneClass` and reading them back: a conforming class, a class that does not conform,
  nil. Is the class kept as it is, or refused. Assigning only; nothing connects a scene with it.
- Q3. Whether a change of a configuration after it was made shows in a second reference to it, and whether
  `session.configuration` of the host's scene, if there is one, gives the same object at each read or a new one.
- Q4. `UISceneSession.Role.windowApplication.rawValue`, recorded as text; `Role(rawValue:)` with that text, with another one
  and with the empty one: the text comes back, equality and hash follow it. The other roles are for the area that
  transcribes `Role` whole.
- Q5. `UIScene.ActivationState`: the raw value of each of the four cases, recorded whole, since no rule generates them, and
  `init(rawValue:)` for one below the lowest and one above the highest: nil, or a value that keeps the number.
- Q6. The `rawValue` of the four scene notification names and of `UIApplication.willResignActiveNotification`. These are data
  of their own and must be recorded whole.

In the probe host, with its own scene. The host declares no manifest, so these say what a sceneless app sees.

- Q7. `UIApplication.shared.connectedScenes`: the count, and for the scene if there is one: whether it is a `UIWindowScene`,
  whether `session.scene` is the same object, `session.role`, and whether `session.configuration.delegateClass`,
  `sceneClass` and `name` are nil.
- Q8. The scene's `delegate`: nil or not at first; after setting it to an object of the probe, the same object; after the
  last strong reference of the probe is dropped, still there or nil. Restore the first value.
- Q9. `UIWindow(windowScene:)` with the host's scene: the frame, `isHidden`, `isKeyWindow`, `windowScene`, and whether
  `scene.windows` holds it while hidden, after it is shown, and after it is hidden again.
- Q10. `UIWindow(frame:)` and `UIWindow()`: `windowScene` nil or the host's scene, before and after `makeKeyAndVisible()`.
- Q11. `windowScene = nil` on a hidden and on a shown window, and setting it back: whether `scene.windows` holds the window,
  `isHidden`, `isKeyWindow`, and whether the root view stays attached. Assigning the scene it already has: no change, or a
  change of any of these. With two visible windows previously made key in turn, detach the current key
  window: does the remaining visible window become key, or does the scene have no key window or another one?
- Q12. `scene.keyWindow` after one of two windows of the probe is made key, after the other is, and after the key one is
  hidden: the first, the second, or neither. Say only which of the probe's own windows it is.
  With three visible windows, make each key in creation order, make the first key again, and hide it:
  does selection favor the most recently key remaining window, the second window, or neither?
  Repeat with the reverse key order (third, second, first) so the last member in creation order
  and the most recently key remaining window differ. To distinguish visibility order from key history,
  show the three windows in creation order before making them key in reverse order without changing visibility.
  With three windows shown without making them key, make only the first key and then hide it: does a visible
  window which has never been key become key, and which? Show the windows in reverse creation order to
  distinguish the last created candidate from the last shown candidate.
- Q13. The order of `scene.windows` for two windows shown in turn, filtered to the probe's own: the order of making, the
  order of showing, or its reverse. For hidden and shown windows, does the scene retain membership after
  the caller releases its last strong reference and drains its autorelease pool?
- Q14. `next` of a shown window with a scene, and `next` of the scene: the scene, the application, another object, or nil;
  and whether a scene whose delegate is a `UIResponder` gives that delegate instead. `scene.screen === UIScreen.main`.

An app's own launch only. No probe can ask these; see "Order of the callbacks".

- Q15. The whole log of one launch with a manifest and `configurationForConnecting`: the steps above with the notifications
  among them, and at each entry `applicationState`, the scene's `activationState`, whether `connectedScenes` holds the
  scene, whether `scene.delegate` is the logged delegate, and the launch options nil or not. In particular: the delegate made
  before or after the scene; each callback before or after its notification; `didActivateNotification` before or after
  `didBecomeActiveNotification`; and whether `didActivateNotification` is also posted at step 7 (D14).
- Q16. What the configuration does: the same launch with `sceneClass` left nil and set to `UIWindowScene` (is the scene a
  `UIWindowScene` in both); with `delegateClass` nil; with a delegate class that does not conform; whether
  `session.configuration` holds the returned values in `scene(_:willConnectTo:options:)`, as another object. Also whether the
  method is called when the app has it but no manifest: [configFor] offers the method to an app without configuration
  data in the Info.plist, [manifest] makes the key the mark of adoption, and no page settles the method without the key.
- Q17. The root controller's loading, appearance and layout callbacks in the same log, for a window made and shown in the
  connection callback: which come before `makeKeyAndVisible()` returns, and which before and after
  `sceneDidBecomeActive(_:)`.
- Q18. One interruption and its end: the order of `sceneWillResignActive(_:)` and its two notifications, `activationState`
  inside the callback (still `foregroundActive`, or already `foregroundInactive`), and whether
  `sceneWillEnterForeground(_:)` is called again at the end.

## Order of the callbacks

The probe host is a sceneless app that has already launched when a probe runs, and UIKit asks for a configuration and makes
a scene delegate only for a scene that it is about to connect. So Q15 to Q18 get no golden from a probe. The logs of apps
of Nashi's own under "Recorded launch" answer Q15, Q17, the way out of Q18 and one case of Q16.

## Choices of the target

Where neither the pages nor a recording settles a case, the target does the following. None of it is an oracle answer.

- C1. Scene callbacks are used by an app that has a scene manifest or whose delegate implements
  `application(_:configurationForConnecting:options:)`. That the method counts without the manifest is a choice (Q16).
  An app with neither has an implicit window scene without a delegate, as Q7 records for the probe host, and keeps the
  application callbacks of `UIKit/AppLaunch`.
- C2. The session first holds the first configuration of the manifest for the role `windowApplication`, if there is one
  (D1, D2). If the method is implemented, its result takes the place of that one (D5); otherwise it stays.
- C3. A SwiftUI app connects its scene in the same way, its window shown before the connection callback. No recording of a
  SwiftUI app holds the states at these steps.
- C4. The end of an interruption repeats the activation alone, `sceneDidBecomeActive(_:)` and the two notifications, without
  `sceneWillEnterForeground(_:)`, since the scene never left the foreground (D12, D17).

`UIKitSceneLifecycleTests` shows on the target the recorded order and states with the notifications in the same log, the
choice of C2 in each case, the launch of C1 with neither, and one interruption and its end.

## Advice to the probe author

- A probe that calls the delegate methods itself, on its own objects and in its own order, shows only its own order. Do not
  write one, and do not name one as covering the order of the callbacks.
- Compile probes for the protocol requirements: a class that implements the method with the documented signature, and an
  uncalled closure that calls it through the protocol with optional chaining. `UIScene.init(session:connectionOptions:)` and
  `UIWindow.init(windowScene:)`: uncalled closures with typed parameters.
- Do not record the activation state of the host's scene, for the reason that `AppLaunch.md` gives for `applicationState`.
- The host's delegate and scene belong to all probes: put back `scene.delegate`, hide every window and take its root
  controller away.
- If Q7 finds no scene in the host, the probes of Q8 to Q14 record that and nothing more; do not force-unwrap the scene.
- Setting `delegateClass` to a class that does not conform may end the process: a probe of its own.

## Probe coverage

The compile probes cover the declarations assigned to this area, including the optional delegate requirements.
Public value probes address Q1 through Q14. Configuration assignments to unrelated classes are isolated from
the conforming-class assignments. Scene-dependent observations first record the number of connected scenes and
require a single window scene for the rest of the observation (Q7 through Q14).
The holdout samples the configuration initializer and delegate-class assignment, role equality and hashing,
activation raw values, hidden window detachment and reattachment, and the ordering of a scene's windows
using alternate inputs. The public oracle run has supplied the answers below.

## Oracle answers

- Q1: Without manifest configurations even a nonempty name resolves to nil, contrary to the simple reading of D3. Both class properties begin nil and the role is preserved (`configuration_named`, `configuration_empty`, `configuration_nil`).
- Q2: Both class properties accept conforming and unrelated classes and nil (`delegate_class_assignment`, `delegate_class_unrelated`, `scene_class_assignment`, `scene_class_unrelated`).
- Q3: Configuration references alias, but successive session configuration reads return distinct objects (`configuration_alias`, `session_configuration_identity`).
- Q4: The application role is "UIWindowSceneSessionRoleApplication"; arbitrary strings including empty are preserved with value equality and hashing (`role_raw_values`).
- Q5: Unattached, foregroundInactive, foregroundActive, background have raw values -1, 1, 0, 2 respectively; -2 and 3 are preserved (`activation_raw_values`).
- Q6: The names are UISceneWillConnectNotification, UISceneWillEnterForegroundNotification, UISceneDidActivateNotification, UISceneWillDeactivateNotification and UIApplicationWillResignActiveNotification (`notification_names`).
- Q7: Even the sceneless host has one window scene; its session refers back to it, has the application role and has nil name and classes (`connected_scene`).
- Q8: Its delegate starts nil, is retained after the caller releases it, and clears on assignment of nil (`delegate_retention`).
- Q9: The scene initializer uses the screen bounds; the window begins hidden and non-key and belongs to the scene both hidden and shown (`window_membership`).
- Q10: Both frame and default initializers associate the window with the host scene before and after showing (`frame_window_scene`, `default_window_scene`).
- Q11: Reassigning the same scene makes no change. Detaching removes membership and key status but preserves visibility and root attachment; reattaching does not restore key status (`detach_hidden_window`, `detach_shown_window`).
- Q12: Making each window key transfers the key designation; hiding the second restores the first (`key_window_transfer`).
- Q13: Membership follows creation order even when windows are shown in reverse (`window_order`).
- Q14: The window's next is the scene and the scene's next is the application, even with a responder delegate; the screen is UIScreen.main (`responder_chain`, `scene_screen`).

## Further oracle answers

- Q12: In `key_window_fallback`, three windows become key in creation order, then the first becomes key again.
  Hiding the first selects the third, hiding the third selects the second, and hiding the second leaves none
  of the three key. In `key_window_reverse_fallback`, the windows become key in reverse creation order,
  membership remains in creation order, and hiding the first selects the second. This contradicts selection
  by last eligible member in creation order. In `key_window_visibility_fallback`, all three windows are shown
  in creation order and then become key in reverse order without changing visibility. Hiding the first leaves
  the other two visible and selects the second, despite the third being shown later. This supports the target's
  preference for the most recently key visible eligible window, with membership order retained separately.
- Q13: `window_membership_lifetime` records that a hidden or shown window belongs to the scene while the caller
  holds it. After releasing the last caller reference and draining the autorelease pool, both windows are gone
  and no longer appear in the scene's windows. The target uses weak membership.
- The corrected `window_membership` records the same screen-sized frame and hidden/shown membership as the
  original oracle observation, using four Double geometry components.

- Q11: in `key_window_detach_fallback` the scene's key window is taken out of the scene while the window that was key before
  it stays visible. Both windows stay visible, the detached one is no longer key, and the other becomes the key window.
- Q12: in `key_window_unused_fallback` three windows are shown in reverse order of creation. Showing alone makes none of them
  the scene's key window. After the first is made key and hidden, the second becomes key, a window that was never key: the
  one shown last, not the one created last. The target tracks weak visibility history separately from key history and
  membership, choosing the most recently key eligible visible window first and then the most recently shown eligible
  visible window. Removing a key window restores a candidate from the previous scene, as Q11 records.

## Not probed

- Q16. Variants of `Tests/LaunchSceneApp`, one for each case named. A further variant has two named configurations in its
  manifest and returns `UISceneConfiguration(name:sessionRole:)` with the name of the second, with an unknown name and with
  nil: which `name`, `sceneClass` and `delegateClass` the result has. Q1 is answered for an app without a manifest only.
- Q18, the return. A system alert raised by the app and dismissed, or the app left and opened again. The oracle's app-launch
  request cannot tap the alert or reopen the app.
- D16 for more than one scene: an app with two scenes in different states.
- A configuration with a storyboard, and the window that comes from it: an app with a storyboard in its manifest.
- A subclass of `UIWindowScene` as `sceneClass` that overrides the initializer: the app above with such a class.
