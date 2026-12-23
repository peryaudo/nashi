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
- `compile_UIApplication_core`, `compile_UIApplication_deprecated`, `compile_UIApplication_members`,
  `compile_UIApplication_messages`, `compile_UIApplication_types`: they compile, and then read members at run time whose
  values no golden records, so they end in `nashiUnimplemented`.

## Declared, without behavior

Alternate icons, remote notifications and remote control events, state restoration, snapshot, shake to edit,
content size category, default-app categories, protected data, scene session refresh, open sessions, multiple scene
support, the typed messages, the deprecated status bar, interaction, keep-alive and badge members, `openURL(_:)`,
`backgroundFetchIntervalMinimum`/`Never`, the background refresh, protected data and screenshot notification names, the
notification settings and default applications URL strings, the `rawValue` of the `OpenExternalURLOptionsKey`
constants, `eventAttribution` among its constants, and every delegate method outside the life cycle (these are never
called).

## Life cycle

- The host process and unit tests move an app without scenes to the background, back and to termination
  (`enterBackground`, `enterForeground`, `terminate`, not public). No host command calls them yet.
- With scenes these end in `nashiUnimplemented`: the scene delegate's background methods and notifications belong to
  `UIKit/SceneLifecycle`.
- A memory warning and a significant time change are never caused: `applicationDidReceiveMemoryWarning(_:)`,
  `applicationSignificantTimeChange(_:)` and their notifications do not happen.
- `applicationDidFinishLaunching(_:)` is never called; when iOS calls it is not specified in the memo.
- `backgroundTimeRemaining` in the background ends in `nashiUnimplemented`.
- Suspension, the expiry of background time and the end of the process for an unended task.

## Behavior not specified or not verified

- `open` of `openSettingsURLString` ends in `nashiUnimplemented`: the target has no Settings.
- `canOpenURL(_:)` and `open` for a scheme that the app itself declares in `CFBundleURLTypes` end in
  `nashiUnimplemented`; a scheme that another app of a device handles (`https`, `mailto`) is one nobody handles here.
- The order of the transitions has no recording yet: see "Not probed" in the memo.
- What `isIdleTimerDisabled` does to a screen: the target never dims.
