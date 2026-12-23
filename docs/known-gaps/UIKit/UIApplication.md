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

## Declared, without behavior

Alternate icons, remote notifications and remote control events, state restoration, snapshot, shake to edit,
content size category, default-app categories, protected data, scene session refresh, open sessions, multiple scene
support, the typed messages, the deprecated status bar, interaction, keep-alive and badge members, `openURL(_:)`,
`backgroundFetchIntervalMinimum`/`Never`, the background refresh notification, the notification settings and default
applications URL strings, and every delegate method outside the life cycle (these are never called).

## Behavior not specified or not verified

- `canOpenURL(_:)` and `open` for a scheme that some app handles, and leaving the app for another.
- The transitions to the background and back and termination have no recording: see "Not probed" in the memo. The
  target can only cause them from the host process.
- Suspension, the expiry of background time and the end of the process for an unended task.
- What `isIdleTimerDisabled` does to a screen: the target never dims.
