<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/AppScene

What the area leaves out. The memo is [docs/spec/SwiftUI/AppScene.md](../../spec/SwiftUI/AppScene.md), whose D, Q and C numbers are used here.
Unless marked "declared", a name has no declaration on the target.

## Not part of the area

- Other scene types: `DocumentGroup`, `DocumentGroupLaunchScene`, `Settings`, `Window`, `UtilityWindow`, `MenuBarExtra`, `AlertScene`, `AssistiveAccess`,
  `ImmersiveSpace`, `RemoteImmersiveSpace`, `WKNotificationScene`. Several of them do not exist on iOS.
- Scene phase: `ScenePhase` and `EnvironmentValues.scenePhase`.
- Commands: `Commands`, `CommandMenu`, `CommandGroup`, `Scene.commands(content:)`, `commandsRemoved()`, `commandsReplaced(content:)` and the
  keyboard shortcuts of a scene.
- Every other modifier of `Scene`: `onChange`, `backgroundTask`, `handlesExternalEvents`, `defaultAppStorage`, the sizes, positions and styles of
  windows, launch and restoration behavior, `environment`, `environmentObject`, `transformEnvironment`, `modelContainer`, `modelContext`, the dialogs.
  With them, the conformance of `ModifiedContent` to `Scene`.
- Window groups with an identifier, a title or a presented value, `PresentedWindowContent`, `openWindow`, and `dismiss` of a window.
- Several windows or scenes, state restoration, `SceneStorage`, and opening by a URL or an activity.
- `UIHostingSceneDelegate` (iOS 26.0), the bridge from a UIKit app to SwiftUI scenes.
- Observable delegates: the adaptor's two initializers for `ObservableObject` and `Observable`, `projectedValue`, and the delegate in the
  environment. An observable delegate class is accepted by the declared `init(_:)` and gets its callbacks; it is in no environment.
- `SceneBuilder.buildOptional(_:)` and `buildLimitedAvailability(_:)`, so `if #available` in the body of an app or scene does not compile.
- Callbacks of the two delegates that `UIKit/SceneLifecycle` and `UIKit/AppLaunch` leave out: the background, the end of a scene, remote notifications,
  shortcuts.

## Types transcribed in part

Their entries are under `SwiftUI/<Type>`, not a target area, with `membersTranscribed` false. `App` is transcribed whole.

| Type | With an entry | Without |
|---|---|---|
| `Scene` | `body`, `Body` | all modifiers |
| `SceneBuilder` | `buildBlock(_:)`, `buildExpression(_:)` | `buildOptional(_:)`, `buildLimitedAvailability(_:)` |
| `WindowGroup` | `init(makeContent:)`, `init(content:)`, the conformance to `Scene` | the initializers with an identifier, a title or a value |
| `UIApplicationDelegateAdaptor` | `init(_:)` for a plain delegate, `wrappedValue`, the conformances | the two other `init(_:)`, `projectedValue` |

## Not verified against the oracle

The probe host is an app that has already launched, so no probe sees the launch of a SwiftUI app. The following is implemented after the
documentation or by a choice of the target, and is not claimed to match the simulator. This entry is the answer to a
finding that asks for its oracle record.

- The order of the callbacks at launch, and of `App.init()`, `body`, the content closure and the two delegates' `init()` among them (Q9).
- Whether `UIApplication.shared.delegate` and the scene's `delegate` are the app's own objects or objects of SwiftUI, and what the scene's
  windows are at each callback (Q10).
- The launch options, and that `applicationDidBecomeActive(_:)` is not called (Q11).
- That the launch does not depend on the scene manifest, and the scene's delegate when the app names none (Q12).
- The class of the window's root controller (Q13). The views of one SwiftUI app's key window are recorded in
  `apps/clean-architecture-swiftui/recorded-trees.json`; no record exists for the window of a minimal app.
- Which of several window groups gets the window (Q14).
- The evaluation and invalidation order after a binding or closure changes state owned by a launched app or custom scene, and the initial environment of those nodes (C8). The target keeps the hosting controller and refreshes its content, with standalone target tests.

## Re-entrant use

Windows or scenes changed from inside a callback, and a second launch in one process (Q8), are outside the area's bound. A probe of the first review
round about them may fail on the target with its golden unchanged and is then named here with both results. There is none yet.
The host probes do not invoke `App.main()` a second time because the call may run the application entry point without returning or restoring the host's launch state.

## Open points that need a further probe

The effect of registering a second adaptor of a different class after reading the first in an unlaunched app is outside the one-adaptor launch scope. The target replaces the registered class and delegate cache. The public records do not establish that sequence.
