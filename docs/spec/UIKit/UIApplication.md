<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIApplication

The application object and its delegate: the life cycle callbacks and notifications, opening URLs, the idle timer,
background tasks, the connected scenes and sending actions. Statements under "Documented behavior" are own-words
summaries of the cited pages; "Oracle answers" states what the public probes recorded.

Read this with `UIKit/AppLaunch` (entry point, sceneless launch, `State`, recorded launch logs), `UIKit/SceneLifecycle`
(scene-based launch and interruption, `connectedScenes`) and `UIKit/TouchEvents` (`sendEvent(_:)`, `sendAction`,
`next`). What those memos record is not repeated as open here.

## Sources

Read 2026-12-23, one page at a time, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. `U` stands for
`https://developer.apple.com/documentation/uikit`. The page of every entry is its `url` in `api-docs/UIKit.json`.

| Tag | Page |
|---|---|
| [App] | U/uiapplication and U/uiapplication-deprecated-symbols |
| [Del] | U/uiapplicationdelegate and U/uiapplicationdelegate-deprecated-symbols |
| [state] | U/uiapplication/applicationstate, U/uiapplication/state and its cases |
| [canOpen] | U/uiapplication/canopenurl(_:) |
| [open] | U/uiapplication/open(_:options:completionhandler:) |
| [settings] | U/uiapplication/opensettingsurlstring |
| [idle] | U/uiapplication/isidletimerdisabled |
| [begin] | U/uiapplication/beginbackgroundtask(expirationhandler:), /beginbackgroundtask(withname:expirationhandler:) |
| [end] | U/uiapplication/endbackgroundtask(_:), /backgroundtimeremaining |
| [taskId] | U/uibackgroundtaskidentifier, /invalid, /init(rawvalue:) |
| [extend] | U/extending-your-app-s-background-execution-time |
| [bgSeq] | U/about-the-background-execution-sequence |
| [toBg] | U/preparing-your-ui-to-run-in-the-background |
| [cycle] | U/managing-your-app-s-life-cycle |
| [notes] | the pages of the `...Notification` members of U/uiapplication named below |
| [calls] | the pages of the `application...(_:)` methods of U/uiapplicationdelegate named below |
| [connected] | U/uiapplication/connectedscenes |
| [send] | U/uiapplication/sendaction(_:to:from:for:) |

## Scope

- The entries of `api-docs/UIKit.json` with the area `UIKit/UIApplication`, `UIKit/UIApplicationDelegate` or
  `UIKit/UIBackgroundTaskIdentifier`. Both types are transcribed whole: every member of the two pages and their
  deprecated-symbol pages, with the nested types and their members.
- Behavior is specified for the members the apps of `apps/` need: the life cycle notifications and delegate calls,
  `openSettingsURLString`, `canOpenURL(_:)` and `open(_:options:completionHandler:)` for a scheme nobody handles,
  `connectedScenes`, `isIdleTimerDisabled`, background tasks and `sendAction(_:to:from:for:)`.
- Every other entry is inventory; `docs/known-gaps/UIKit/UIApplication.md` names it.

## Declarations

- `UIApplication` and `UIApplicationDelegate` are isolated to the main actor [App], [Del]. The notification names and
  URL strings, `canOpenURL(_:)`, the three background task members, `backgroundTimeRemaining`,
  `isProtectedDataAvailable` and `isDefault(_:)` are `nonisolated` on their pages.
- The expiration handler is `@MainActor @Sendable` and optional with default nil [begin]; the completion of `open` is
  `@MainActor @Sendable` and optional [open].
- `UIBackgroundTaskIdentifier` is a structure over an `Int`, `Hashable` and `Sendable`, with the constant `invalid`
  [taskId].
- Delegate requirements are optional Objective-C requirements with the selectors the pages give. Where a page shows an
  asynchronous form beside the completion-handler form, the target declares the latter only: one selector, one
  requirement.
- `UIApplication.OpenURLOptionsKey` and `ExtensionPointIdentifier` bridge to `NSString`, as `LaunchOptionsKey` does, so
  that they can stand in an Objective-C method.

## Documented behavior

Life cycle

- D1. An app with scenes gets its transitions through the scene delegates; the application delegate's
  `applicationDidBecomeActive`, `applicationWillResignActive`, `applicationDidEnterBackground` and
  `applicationWillEnterForeground` are then not called [calls], [cycle]. UIKit posts the four matching notifications
  in either kind of app [calls].
- D2. A sceneless app's sequence from the foreground to the background: `applicationWillResignActive`, then
  `applicationDidEnterBackground`, then the snapshot, then possibly suspension [bgSeq]. An app launched or resumed in
  the background gets `applicationDidEnterBackground` before the event is delivered [bgSeq].
- D3. Coming back, `applicationWillEnterForeground` is always followed by `applicationDidBecomeActive`, which moves the
  app from inactive to active [calls].
- D4. Around each call: `willEnterForegroundNotification` is posted shortly before `applicationWillEnterForeground`;
  `didBecomeActiveNotification` after `applicationDidBecomeActive`; `willResignActiveNotification` after
  `applicationWillResignActive`; `didEnterBackgroundNotification` about the same time as
  `applicationDidEnterBackground`, the page not saying which is first; `willTerminateNotification` after
  `applicationWillTerminate` [calls]. `didFinishLaunchingNotification` follows the launch [calls] (`AppLaunch` records
  it).
- D5. The object of `didEnterBackgroundNotification` and `willEnterForegroundNotification` is the application, with no
  `userInfo`. `willTerminateNotification` and `didReceiveMemoryWarningNotification` have no `userInfo` [notes].
- D6. In a scene-based app the foreground notification reflects the aggregate of the scenes: it is posted when the
  aggregate goes from background to foreground, around launch for a launch into the foreground, and not for a launch
  into the background [notes]. The application's state is that of the most active scene; a scene-based app starts in
  `background`. A sceneless app is `inactive` at launch and then `active` or `background` [state].
- D7. A passing interruption (an alert, the app switcher, a system panel) makes the app inactive and then active again,
  without the background [state], [toBg].
- D8. `applicationWillTerminate` is generally not called when the user quits an app that supports the background; it can
  be called for an app running, not suspended, in the background [calls]. It has about five seconds, as has
  `applicationDidEnterBackground` [calls].

Opening URLs

- D9. `open` is asynchronous and calls its completion on the main thread; it passes false when no app handles the
  scheme. It does not need the scheme to be declared [open], [canOpen].
- D10. `canOpenURL(_:)` is true when an installed app handles the scheme and false otherwise. An app must list the
  schemes it asks about under `LSApplicationQueriesSchemes`; for an unlisted one the answer is always false. It may be
  called off the main thread. It is deprecated from iOS 27.0, after the pinned iOS 26.2 [canOpen].
- D11. `openSettingsURLString` is the string from which a URL is made that opens the app's page in Settings, through
  `open` [settings].

Idle timer

- D12. `isIdleTimerDisabled` is false by default and, set to true, stops the system from dimming the screen when there
  is no touch input [idle].

Background tasks

- D13. `beginBackgroundTask` returns a unique identifier for a new task, which `endBackgroundTask(_:)` takes. It returns
  `invalid` when running in the background is not possible. It can be called at any time, several times for parallel
  tasks, each ended on its own, and from a thread other than the main one [begin], [end].
- D14. The expiration handler is called synchronously on the main thread shortly before the background time runs out, or
  when the system cannot grant the assertion. A task not ended in time ends the process [begin], [extend].
- D15. Without a name, one is made from the calling function; the name is for the debugger only [begin].
- D16. `backgroundTimeRemaining` is meaningful only after the app is in the background with a task begun in the
  foreground [end].

Scenes

- D17. `connectedScenes` holds the scenes that are in memory, in the foreground or not [connected].
  `UIKit/SceneLifecycle` records what it holds: one window scene, also in a sceneless app.

Actions

- D18. `sendAction(_:to:from:for:)` sends the selector to the target; with a nil target it starts at the first responder
  and goes up the chain. It returns true when an object handled it. The action may take no argument, the sender, or the
  sender and the event. A subclass may override it [send]. `UIKit/TouchEvents` Q11 records the three forms and the
  nil-target search.

## What the target has to do

- The target has no other app, Settings, Home button or system alert. A scheme nobody handles is therefore every scheme
  an app does not handle itself; what the oracle answers for it is U9 to U12.
- The transitions into the background and back, and termination, have to be implemented as transitions inside UIKit that
  the host process or a unit test can ask for, as `SceneLifecycle` does for the interruption. The request is not public
  API and no probe calls it. Their order is the one an app launch on the oracle records ("Not probed"); until then it
  is D2 to D4.
- Nothing suspends a process on the target and no background time runs out unasked.

## Oracle answers

The questions U1 to U16 and what the goldens of the named probes (`UIKit/UIApplication/...`) record.

- U1. `isIdleTimerDisabled` is false as found and then holds the last assignment, also across turns of the run loop
  (`idle_timer_as_found_then_true`, `idle_timer_set_false_again`, `idle_timer_last_assignment`,
  `idle_timer_across_run_loop`).
- U2. `invalid.rawValue` is 0; `init(rawValue:)` keeps any `Int`, equal raw values are equal and hash alike, and only 0
  equals `invalid` among 0, 1, -1 and `Int.max` (`background_identifier_*`).
- U3, U5. Tasks begun in turn, by either method and with any name, the same name twice included, get valid identifiers
  each one greater than the one before (`background_task_sequence`, `..._shared_sequence`, `..._same_name_twice`,
  `..._names`). One was begun off the main thread too (`..._begun_off_main`).
- U4. A task begun after all others ended gets a greater identifier (`background_task_after_all_ended`).
- U6. Ending `invalid`, an ended identifier or one never given returns (`background_task_end_invalid`, `..._twice`,
  `..._never_given`).
- U7. `endBackgroundTask` does not call the expiration handler and releases it (`background_task_handler_after_end`,
  `..._release`).
- U8. In the foreground `backgroundTimeRemaining` is `Double.greatestFiniteMagnitude`, with a task and without
  (`background_time_without_task`, `..._with_task`).
- U9. `canOpenURL` is false for the made-up scheme, in capitals too, and for a relative path, and true for
  `openSettingsURLString` (`can_open_*`). It is false for `APP-SETTINGS:` (`can_open_settings_scheme_capitals`).
- U10 to U12. `open` of the made-up scheme or of a relative path completes with false, also with `universalLinksOnly`
  and in the asynchronous form. The completion runs on the main thread, not before `open` returns, and after a block
  queued on the main queue just after `open`. A nil completion is accepted. No life cycle notification follows
  (`open_*`); none follows a background task either (`background_task_posts_no_life_cycle`).
- U13. `openSettingsURLString` is `app-settings:`, which `URL(string:)` takes with the scheme `app-settings`
  (`settings_string_text`, `settings_string_url`). The `rawValue` of
  `OpenExternalURLOptionsKey.universalLinksOnly` is `UIApplicationOpenURLOptionUniversalLinksOnly`, that of
  `.eventAttribution` is `UIApplicationOpenExternalURLOptionsEventAttributionKey` (`open_external_option_key_strings`).
- U14. `connectedScenes` gives the same object each time (`connected_scenes_same_element`, `..._after_run_loop`).
- U15. A `sendAction` from inside an action is delivered at once; both calls return true (`send_action_reentrant`).
  A method returning false still counts as handled (`send_action_method_returning_false`).
- U16. Each of the eight notification names is `UIApplication` followed by the member's name with a capital first
  letter (`notification_names_background`, `notification_names_other`).

A nil target and a target that does not implement the selector are answered by `TouchEvents` (Q11 and "Ended the
process"): the latter ends the process.

## Not probed

A probe runs in a host that is already active and cannot send it to the background. A probe that calls delegate methods
itself shows only its own order. These need apps of Nashi's own whose launch is logged, as `AppLaunch` and
`SceneLifecycle` use:

- A sceneless app that logs every delegate call and notification of D1 to D5 with `applicationState`, and then opens
  `openSettingsURLString`: the order on the way out, including where `didEnterBackgroundNotification` stands
  relative to the call.
- The same for an app with a scene delegate, with `sceneDidEnterBackground(_:)` and its notification.
- In the same apps a background task begun in `applicationDidEnterBackground` or its scene counterpart:
  `backgroundTimeRemaining` there, and whether the identifier differs from `invalid`.
- The return to the foreground, a memory warning and termination: the oracle's app-launch request has no way to cause
  them. Settles D3, D7 and D8.
- `canOpenURL` for a declared scheme that no app handles: an app with `LSApplicationQueriesSchemes`.
- Whether `applicationDidFinishLaunching(_:)` is called for a delegate that does not implement
  `application(_:didFinishLaunchingWithOptions:)`, and where it stands. The sceneless app above has that shape: it
  implements `applicationDidFinishLaunching(_:)` and neither `application(_:willFinishLaunchingWithOptions:)` nor
  `application(_:didFinishLaunchingWithOptions:)`. It logs the call and sets up its window there, and registers its
  notification observers in the delegate's `init()`, so that the rest of the log arrives whether or not the method is
  called. No probe can show this: the probe host has launched before a probe runs.
- The raw value of the first identifier of a process. The same app, on its first `applicationDidBecomeActive`, before
  anything else begins a task, calls `beginBackgroundTask(expirationHandler:)`, logs the identifier's `rawValue` and
  ends the task. No probe can record it: the oracle runs the probes of a request in one process, so the value a probe
  sees depends on the tasks begun before it. The probes record the differences between successive identifiers.

Until the first identifier is recorded, the target's counting from 1 is Nashi's own choice.

`Tests/LifeCycleApp` is the sceneless app of the first item above; `Tests/app-recordings/UIKit_UIApplication.json` asks
for its recording; the two items before this paragraph are part of what it has to log. Until that is committed, the target's order is D2 to D4, with the delegate method before the
notification where D4 leaves it open (the way into the background).

## Advice to the probe author

- At most eighty public probes for the whole item, compile probes included. The compile probes named in `api-docs`
  are grouped; those ending in `_absent_types` name types the target does not have and fail there.
- Do not open any URL that an app on the simulator handles (`http`, `https`, `mailto`, the Settings string): it leaves
  the host.
- Restore `isIdleTimerDisabled`, end every background task that was begun, remove observers.
- Do not record `applicationState` of the host (`AppLaunch`).
