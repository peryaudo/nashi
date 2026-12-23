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

## Not verified against the oracle: other configurations, other interruptions

The launch of an app whose delegate returns a configuration with a `delegateClass` alone, and the way out of the active
state when the app opens Settings, are recorded and matched (memo, "Recorded launch"). These are not:

- **Other choices of the configuration.** The first configuration of a manifest that lists some, what a name the manifest
  has resolves to, an explicit `sceneClass`, a nil or a wrong `delegateClass`, and the method without the manifest, which the
  target counts. Kept: an oracle request records one app, and each case needs an app of its own. A subclass of
  `UIWindowScene` as `sceneClass` is not supported and ends in `nashiUnimplemented`. Manifest class names resolve through
  the Objective-C runtime or a module-qualified Swift type name. In a target launch test, lookup of a Swift delegate by its
  unqualified custom Objective-C name failed. The configuration tests use module-qualified Swift class names.
- **The return from an interruption, and other causes of one.** Whether `sceneWillEnterForeground(_:)` comes again, and the
  order of the activation at the end. Kept: the oracle's app-launch request cannot tap a system alert or reopen the app.
- **Causing an interruption on the target.** An app with scenes cannot: opening
  `UIApplication.openSettingsURLString` is unimplemented there, and there is no other app, alert or Home button. Only a request inside UIKit, by the host process or a unit
  test, causes it.
- **A SwiftUI app's launch.** It takes the same path (memo, C3), without a recording of these states.
