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

## Not verified against the oracle: launch, configuration choice, interruption

The points below are implemented after the documentation. No oracle record exists for them, so they are not claimed to match
the simulator. The probe host is an app that has already launched, so a probe inside it cannot see UIKit ask for a
configuration, make a scene delegate or call it, and no public call starts or ends an interruption. This entry is the answer
to a finding that asks for their oracle record: this area adds no probe and no oracle request for them.

Unit tests of the target hold it to the documented order. `UIKitSceneLifecycleTests.testSceneLaunchAndInterruption` logs
the callbacks, root controller callbacks and notifications together. `testSceneConfigurationSelection` exercises the method
alone, a manifest with two configurations alone, both, and neither. These tests have no oracle record.

- **Order at launch.** The order of callbacks and notifications of a standalone launch of a scene-based app, from the
  application delegate's `init()` to `sceneDidBecomeActive(_:)`; the root controller's callbacks among them; and the states of
  the application and the scene at each entry. The pages give the order of the steps. The order inside a step (state, then
  callback, then the scene's notification, then the application's) is a choice of the target.
- **Choice of the configuration at launch.** The first configuration of the manifest for the role, or the result of
  `application(_:configurationForConnecting:options:)`; what a configuration name that the manifest has resolves to; the scene
  made for a nil `sceneClass`; a nil or a wrong `delegateClass`; and whether the method counts without the manifest, which
  the target assumes. A subclass of `UIWindowScene` as `sceneClass` is not supported and ends in `nashiUnimplemented`.
  Manifest class names resolve through the Objective-C runtime or a module-qualified Swift type name. In a target
  launch test, lookup of a Swift delegate by its unqualified custom Objective-C name failed. The configuration tests
  use module-qualified Swift class names.
- **Interruption.** `sceneWillResignActive(_:)`, its notifications, the state inside the callback and the return to the active
  state. The target has no interruption of its own: only a request inside UIKit, by the host process or a unit test, causes it.

The memo lists the open answers as Q15 to Q18 and the target's choices as C1 to C4. `UIKit/AppLaunchStandalone` in the backlog
records the launch of a scene-based app on the oracle, and the interruption if the oracle can produce one, and then removes
these entries or keeps them with the reason.
