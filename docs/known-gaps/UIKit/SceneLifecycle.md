<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/SceneLifecycle

What the area leaves out. The memo is `docs/spec/UIKit/SceneLifecycle.md`.

## Not part of the area

- Multiple scenes: `UIApplicationSupportsMultipleScenes`, requests to open, refresh or destroy a scene session,
  `UIApplication.openSessions`, `application(_:didDiscardSceneSessions:)`, scenes on an external display, CarPlay and the
  roles other than `windowApplication`, and the aggregation of several scenes into the application's state.
- State restoration: `stateRestorationActivity(for:)`, `scene(_:restoreInteractionStateWith:)`, the session's
  `stateRestorationActivity`, `userInfo` and `persistentIdentifier`, `extendStateRestoration()`, `completeStateRestoration()`.
- URL contexts: `scene(_:openURLContexts:)`, `UIScene.ConnectionOptions.urlContexts`, `UIOpenURLContext` beyond its
  declaration, and `UIScene.open(_:options:completionHandler:)`. An app's `scene(_:openURLContexts:)` is only a method of its
  own class here: the protocol does not declare it and the target never calls it.
- The other reasons for a connection in `UIScene.ConnectionOptions`: user activities, Handoff, shortcut items, notification
  responses, CloudKit shares and the rest. The class has no members here.
- User activities in the scene's delegate.
- The background and the end of a scene: `sceneDidEnterBackground(_:)`, `sceneDidDisconnect(_:)` and their notifications,
  with `applicationWillResignActive(_:)` and the other transitions of an app without scenes.
- Storyboards: `UISceneConfiguration.storyboard` and the window that comes from one.

## Types transcribed in part

These have `membersTranscribed` false in `api-docs/UIKit.json`; the area of the type has to complete them.

| Type | Entries made here or in `FirstAppInventory` | Left out |
|---|---|---|
| `UIScene` | the initializer, `session`, `delegate`, `activationState` with `ActivationState` (whole), four notifications | `title`, `subtitle`, activation and destruction conditions, protection manager, pointer lock, the message types, the conformances |
| `UIWindowScene` | `windows`, `keyWindow`, `screen`, `next` | traits, geometry and its updates, orientation, size restrictions, status bar, title bar, focus, windowing behavior, sharing, display links, the conformances |
| `UISceneSession` | `role`, `scene`, `configuration` | `persistentIdentifier`, `userInfo`, `stateRestorationActivity`, `init(coder:)`, the conformances |
| `UISceneSession.Role` | `windowApplication`, the initializer, `rawValue`, the conformances | the other roles |
| `UISceneConfiguration` | `init(name:sessionRole:)`, `name`, `role`, `sceneClass`, `delegateClass` | `init()`, `init(name:)` (iOS 27.0), `init(coder:)`, `storyboard`, the conformances, `NSCopying` among them |
| `UISceneDelegate`, `UIWindowSceneDelegate` | the connection, the foreground, the two activation callbacks, `window` | every other method |
| `UIApplicationDelegate` | `application(_:configurationForConnecting:options:)`, besides those of `AppLaunch` | see `AppLaunch.md` |

## Not verified against the oracle: the order of the callbacks

A probe runs in a host without scenes that has already launched, so none sees UIKit ask for a configuration, make a scene
delegate or call it. These have no oracle record and must not be reported as matching:

- The order from the application delegate's `init()` to `sceneDidBecomeActive(_:)`, with the notifications and the root
  controller's callbacks among them, and the states of the application and the scene at each entry. The memo gives the
  documented part of the order.
- The scene made for a nil `sceneClass`, a subclass as `sceneClass` (currently unsupported), a nil or a wrong `delegateClass`, and whether the delegate method counts without
  the Info.plist key.
- `sceneWillResignActive(_:)`, its notifications and the return to the active state. The target has no interruption of its
  own: only a request of the host process or a unit test can cause it.

They wait for an app of Nashi's own whose launch the oracle logs (`harness/oracle-app-launch-log` in the backlog).
`UIKit/AppLaunchStandalone`, the item behind it, has the sceneless launch only, so the scene-based log needs a line of its own.

## Public probe pending correction

- `window_membership`: the Linux host traps in the recorder on the CGRect geometry value. The probe should record the four scalar frame components as an array, as the window frame probes in AppLaunch do. The oracle already records those components.
