<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIApplication

What the area leaves out. The memo is `docs/spec/UIKit/UIApplication.md`. `api-docs/UIKit.json` lists every member of
https://developer.apple.com/documentation/uikit/uiapplication, of
https://developer.apple.com/documentation/uikit/uiapplicationdelegate and of their two pages of deprecated symbols,
with the nested types, read on 2026-12-23. An entry without specified behavior in the memo is inventory: where it is
declared, its body is `nashiUnimplemented`.

## Members whose signature names a type the target does not have

Transcribed, not declared; their compile probes (`..._absent_types`) fail on the target.

- `UIApplication`: `activateSceneSession(for:errorHandler:)`, `requestSceneSessionActivation(_:userActivity:options:errorHandler:)`,
  `requestSceneSessionDestruction(_:options:errorHandler:)` (the scene request types); `backgroundRefreshStatus`;
  `registerObject(forStateRestoration:restorationIdentifier:)`; `shortcutItems`; `userInterfaceLayoutDirection`;
  `supportedInterfaceOrientations(for:)`, `statusBarOrientation`, `setStatusBarOrientation(_:animated:)`,
  `statusBarStyle`, `setStatusBarStyle(_:animated:)`, `setStatusBarHidden(_:with:)`; the local notification members
  `scheduleLocalNotification(_:)`, `presentLocalNotificationNow(_:)`, `cancelLocalNotification(_:)`,
  `scheduledLocalNotifications`; `registerUserNotificationSettings(_:)`, `currentUserNotificationSettings`,
  `registerForRemoteNotifications(matching:)`, `enabledRemoteNotificationTypes()`.
- The conformances of `UIApplication` to `UIActivityItemsConfigurationProviding`, `UIPasteConfigurationSupporting`,
  `UIResponderStandardEditActions` and `UIUserActivityRestoring`.
- `UIApplicationDelegate`: `application(_:continue:restorationHandler:)`, `application(_:handlerFor:)`,
  `application(_:handle:completionHandler:)`, `application(_:supportedInterfaceOrientationsFor:)`, the two status bar
  orientation methods, `application(_:didReceive:)`, the two `handleActionWithIdentifier` methods for a local
  notification, `application(_:didRegister:)`, `application(_:performActionFor:completionHandler:)`,
  `application(_:userDidAcceptCloudKitShareWith:)`.

## Delegate requirements not declared for other reasons

- `application(_:didReceiveRemoteNotification:fetchCompletionHandler:)` and
  `application(_:performFetchWithCompletionHandler:)`: `UIBackgroundFetchResult` is declared, but not as a type an
  Objective-C requirement can carry.
- The asynchronous forms of the delegate's completion-handler methods.

An app's method with one of these names is only a method of its own class on the target, and is never called.

## Not declared for other reasons

- `systemPrefersReducedResourceUsage`, its notification and its message type are from iOS 27.0, after the pinned 26.2.
- `UIMinimumKeepAliveTimeout`, `UIApplicationOpenNotificationSettingsURLString` and `UIRemoteNotificationType` are
  top-level symbols of the deprecated pages, not members, and have no entries.

## Public probes left failing

- `compile_UIApplication_absent_types`, `compile_UIApplicationDelegate_absent_types`: they name the types of the first
  section above, and modules the target does not have (CloudKit among them).

## Declared, without behavior

Alternate icons, remote notifications and remote control events, state restoration, snapshot, shake to edit,
content size category, default-app categories, protected data, scene session refresh, open sessions, multiple scene
support, the typed messages, the deprecated status bar, interaction, keep-alive and badge members, `openURL(_:)`,
`backgroundFetchIntervalMinimum`/`Never`, the background refresh, protected data and screenshot notification names, the
notification settings and default applications URL strings, the constants of `LaunchOptionsKey` beyond those of
`UIKit/AppLaunch`, of `OpenURLOptionsKey` and of `ExtensionPointIdentifier`, and every delegate method outside the life
cycle (these are never called).

## Life cycle

- `nashi lifecycle background|foreground|terminate` moves a running app. `memory-warning` is not delivered:
  `applicationDidReceiveMemoryWarning(_:)`, `applicationSignificantTimeChange(_:)` and their notifications do not
  happen.
- With scenes, an app's `sceneDidEnterBackground(_:)` and `sceneDidDisconnect(_:)` are never called and their
  notifications are not posted: `UIKit/SceneLifecycle` leaves them out.
- `backgroundTimeRemaining` in the background, after the calls that announce it, ends in `nashiUnimplemented`.
- Suspension, the expiry of background time and the end of the process for an unended task.

## Behavior not specified or not verified

- `open` of `openSettingsURLString` leaves an active app, and nothing shows Settings. An app without scenes goes to the
  background; one with scenes resigns and waits for the host. In other states, or with `universalLinksOnly`, it ends in
  `nashiUnimplemented`.
- With scenes, the time from that resignation to the background is known to half a second, from one recording: the
  target takes 1 s.
- `canOpenURL(_:)` and `open` end in `nashiUnimplemented` for a scheme the app declares in `CFBundleURLTypes` and for
  `http`, `https`, `mailto`, `tel`, `sms`, `facetime` and `facetime-audio`, which system apps handle. Any other scheme
  is one nobody handles, system apps' undocumented ones included.
- The return to the foreground and termination have no recording: see "Not probed" in the memo.
- What `isIdleTimerDisabled` does to a screen: the target never dims.
- Review finding open, not verified against the oracle: `docs/spec/UIKit/UIApplication.md`:214: In an app with scenes, the order of UIApplication.didEnterBackgroundNotification (and the state at its posting) against the scene delegate's callbacks on the way to the background is open, not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIApplication.swift`:108: `UIApplication.shared.applicationState` and the scene's `activationState` read in a SwiftUI app's `App.init`, before launch finishes.
