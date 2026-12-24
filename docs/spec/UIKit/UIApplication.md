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
  that neither the app itself nor a system app of D19 handles; what the oracle answers for it is U9 to U12.
- The transitions into the background and back, and termination, are transitions inside UIKit that the host asks for
  (`nashi lifecycle`, PROMPT.md §8.1). The request is not public API and no probe calls it. The way into the background
  follows "Recorded launch"; the return and termination follow D3, D4 and D8.
- Nothing suspends a process on the target and no background time runs out unasked.

## Schemes of system apps

- D19. Apple's apps handle `mailto`, `tel`, `sms`, `facetime` and `facetime-audio`, and web addresses (`http`, `https`)
  go to Safari or to Maps, YouTube and the like
  (https://developer.apple.com/documentation/xcode/defining-a-custom-url-scheme-for-your-app,
  https://developer.apple.com/library/archive/featuredarticles/iPhoneURLScheme_Reference/). No golden records what
  `canOpenURL` or `open` answer for them, and the target has none of those apps: both members end in
  `nashiUnimplemented` for these schemes. Schemes of system apps that those pages do not name are answered as schemes
  nobody handles.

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

## Recorded launch

`Tests/LifeCycleApp.recorded-launch.json` is the log of `Tests/LifeCycleApp`: an app without scenes, whose delegate has
`applicationDidFinishLaunching(_:)` and neither launch method with options, and which opens `openSettingsURLString` a
second after it became active. Application states and scene activation states are those of each line.

| Records, in order | `applicationState` | scene |
|---|---|---|
| delegate `init()` | background | none connected |
| `applicationDidFinishLaunching(_:)`, `didFinishLaunchingNotification` | inactive | foregroundInactive |
| `applicationDidBecomeActive(_:)`, then the first task's `rawValue`, 3, then `didBecomeActiveNotification` | active | foregroundActive |
| `open` of the Settings URL returns | active | foregroundActive |
| `applicationWillResignActive(_:)`, `willResignActiveNotification` | active | foregroundInactive |
| the completion of `open`, with true | inactive | foregroundInactive |
| `applicationDidEnterBackground(_:)`, `didEnterBackgroundNotification` | background | background |

In `applicationDidEnterBackground(_:)` a task just begun is valid and `backgroundTimeRemaining` is still
`Double.greatestFiniteMagnitude`. Both notifications of the way out have the application as object and no `userInfo`.

## Not probed

A probe runs in a host that is already active and cannot send it to the background, and the recorded app is one
configuration. These need further apps of Nashi's own:

- An app with a scene delegate that goes to the background and back: the target posts the application's notifications
  after the scene's own callbacks, as the recorded resignation of `UIKit/SceneLifecycle` does, and calls none of the
  delegate's transition methods (D1). Its `open` of the Settings URL calls the completion with true at the
  resignation, as the sceneless recording does, and goes on to the background 2 s later: `Tests/LaunchResignApp` was
  still inactive after 1 s, and `Tests/ScenePhaseApp` was in the background within 3 s. Neither log carries a time,
  so the 2 s is the target's choice inside those bounds. A further recorded app would settle it: after it opens the
  Settings URL, it logs the time from `sceneWillDeactivate` to `sceneDidEnterBackground`, rounded coarsely (to 0.5 s),
  because `tools/app-launch-log` compares lines exactly. No area probe can observe this.
- A delegate that has `applicationDidFinishLaunching(_:)` besides a launch method with options: the target calls it only
  when `application(_:didFinishLaunchingWithOptions:)` is missing, in an app with scenes too.
- The return to the foreground, a memory warning and termination: the oracle's app-launch request has no way to cause
  them. The target follows D3, D4 and D8 when `nashi lifecycle` asks for the return or the end.
- `backgroundTimeRemaining` later in the background: the target ends there in `nashiUnimplemented`.
- `open` of the Settings URL from an app that is not active, or with `universalLinksOnly`: the same.
- `canOpenURL` for a declared scheme that no app handles: an app with `LSApplicationQueriesSchemes`.

## Advice to the probe author

- At most eighty public probes for the whole item, compile probes included. The compile probes named in `api-docs`
  are grouped; those ending in `_absent_types` name types the target does not have and fail there.
- Do not open any URL that an app on the simulator handles (`http`, `https`, `mailto`, the Settings string): it leaves
  the host.
- Restore `isIdleTimerDisabled`, end every background task that was begun, remove observers.
- Do not record `applicationState` of the host (`AppLaunch`).
