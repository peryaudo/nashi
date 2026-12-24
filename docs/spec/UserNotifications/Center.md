<!-- SPDX-License-Identifier: Apache-2.0 -->
# UserNotifications/Center

Spec memo for `UNUserNotificationCenter` as the fake that PROMPT.md §8 L6 allows: what an app gets that is freshly
installed and whose person has answered nothing. The public oracle records establish the answers below. The declarations the first app needed, their compile probes
and the answers about `Sendable` are in [FirstAppInventory.md](FirstAppInventory.md).

## Sources

Read 2026-12-19, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`N` stands for `https://developer.apple.com/documentation/usernotifications`, `C` for `N/unusernotificationcenter`,
`T` for `N/unnotificationsettings`.

| Tag | Page |
|---|---|
| [center] | C |
| [current] | C/current() |
| [delegate] | C/delegate |
| [settings-call] | C/getnotificationsettings(completionhandler:) |
| [request-call] | C/requestauthorization(options:completionhandler:) |
| [asking] | N/asking-permission-to-use-notifications |
| [settings] | T |
| [status] | T/authorizationstatus |
| [center-setting] | T/notificationcentersetting |
| [alert-style] | T/alertstyle |
| [critical] | T/criticalalertsetting |
| [setting] | N/unnotificationsetting, with its cases |
| [style] | N/unalertstyle, with its cases |
| [previews] | N/unshowpreviewssetting, with its cases |
| [options] | N/unauthorizationoptions, with its members |
| [delegate-type] | N/unusernotificationcenterdelegate, with its methods |

The other member pages were read for their declarations only. Each is the `url` of its entry.

## Scope

Behavior specified here: `current()`; `delegate`; `getNotificationSettings(completionHandler:)` and `notificationSettings()`;
`requestAuthorization(options:)` and its completion form, until an answer comes; every property of the
`UNNotificationSettings` so obtained; the raw values of the four enumerations and of `UNAuthorizationOptions`.

Outside: scheduling, delivery, the badge, categories, archiving, every state after an answer. These trap, and
[the gaps file](../../known-gaps/UserNotifications/Center.md) names them.
[LocalNotifications.md](LocalNotifications.md) specifies scheduling, delivery and the person's answer, and there
replaces what this memo says of option sets other than those of Q6 and Q7.

Owned types (ADR-0186), all transcribed whole: `UNUserNotificationCenter`, `UNUserNotificationCenterDelegate`,
`UNNotificationSettings`, `UNAuthorizationStatus`, `UNAuthorizationOptions`, and the three enumerations that the settings
return and nothing else here uses, `UNNotificationSetting`, `UNAlertStyle`, `UNShowPreviewsSetting`.
`UNNotificationCategory` is declared as a name without members, because two methods need the type. It stands under
`UserNotifications/Category` with `membersTranscribed` false; that is a name given here, and no item is queued for it.

## Documented behavior

- D1. `current()` gives the app's one shared center; an app does not create a center itself [current] [center].
- D2. `delegate` is weak, optional and settable [delegate]. An app sets it before it finishes launching, so as not to miss
  notifications [delegate] [delegate-type].
- D3. The center may be used from any thread, also at the same time, and works through requests one after another in the
  order they were made [center].
- D4. The settings handler runs asynchronously, possibly on a background thread [settings-call].
- D5. The status is `notDetermined` in an app that has never requested authorization [status].
- D6. An app's first request makes the system prompt the person. The answer is stored, and later requests do not prompt. The
  handler runs after the status has been determined, possibly on a background thread [request-call].
- D7. With `provisional` among the options there is no prompt: the first call grants at once and the status becomes
  `provisional` [asking].
- D8. The page of `notificationCenterSetting` calls `enabled` its default [center-setting]. It does not say whether that
  holds before authorization; see Q4.
- D9. `UNNotificationSetting`: `notSupported` is a setting the app does not have, `disabled` and `enabled` one that is
  off or on [setting]. Critical alerts need an entitlement from Apple [critical].
- D10. `UNAlertStyle` is the style on an unlocked device: `none`, `banner`, `alert` (a modal) [style]. `alertStyle` is described
  for an app whose alerts are authorized [alert-style].
- D11. `UNShowPreviewsSetting`: `always`, also on a locked device; `whenAuthenticated`, only when unlocked; `never` [previews].
- D12. A settings object is obtained from the center and not created by the app [settings].

## The fake on the target

- `current()` gives one object for the whole process, and `delegate` holds weakly what the app assigns (D1, D2).
- The settings are those of a fresh app, with the values the oracle records for Q4.
- A request for authorization with exactly `[.alert, .sound]` stays without an answer: there is no person and no prompt. The `async` call
  stays suspended, the handler is not called, and the status remains as Q6 records. Answering at once with
  `false`, with `true` or with an error would be an arbitrary value (PROMPT.md §2.3.2), since D6 puts the answer after the person's.
- Answers given through `nashi` (§8 L6) are not part of this item. So a request with `provisional`, which D7 answers without a
  person, traps. An empty request returns false without an error and leaves authorization undetermined (Q7).
- All other option sets have unspecified outcomes and trap through `nashiUnimplemented` until observed. The known gaps file lists them.

## Oracle answers

- Q1. `current_identity` and `current_background` record identity and equality on repeated calls and on a background thread.
- Q2. `a_delegate_initial`, `delegate_assignment`, `delegate_clear` and `delegate_weak` record an initially nil delegate,
  identity after assignment, nil after clearing, and release followed by nil when the last strong reference goes away.
- Q3. `handler_timing` records that the settings callback arrives and runs off the main thread. It does not record
  whether the callback runs before or after the call returns: the two events are on different threads and nothing
  orders them, so the answer depends on scheduling. `handler_not_synchronous` asks instead whether the call returns
  without waiting for the callback: the callback waits, for a bounded time, for a gate that the caller opens only
  after the call has returned. It records that the callback finished and found the gate opened, so the call returns
  without waiting for it.
  `handler_order` records callback order 0, 1, 2 for three successive calls.
- Q4. `fresh_settings` records all fifteen properties: authorization is `notDetermined`, alert style is `none`,
  previews are `always`, and `providesAppNotificationSettings` is false. All eleven notification settings are
  `notSupported`, including `notificationCenterSetting`, so D8's documented default does not describe the fresh state.
- Q5. `fresh_settings_async` records the same fifteen values. `settings_equality` records distinct objects that
  compare equal and have equal hashes. A private concrete fresh-settings class implements these inherited NSObject behaviors.
- Q6. `zz_request_async` and `zz_request_completion` record no answer for an alert and sound request within
  the bounded wait, with a successful settings callback and unchanged `notDetermined` status.
- Q7. `zz_request_z_empty_async` and `zz_request_z_empty_completion` record that both requests were made from
  the fresh state and answered within the bounded wait with false and no error. Settings also answered,
  and authorization remained `notDetermined`. Thus the empty request is answered independently of a person's
  authorization decision, unlike the nonempty request in Q6. D6 does not describe this empty-options outcome.
  `zz_request_z_empty_timing` records only the completion's arrival and thread, which do not use the authorization
  status, so the probe neither reads nor records it: the oracle's device was once found authorized (status 2),
  and a golden that records the status holds what the device had stored.
  `zz_request_z_empty_not_synchronous`, with the same gate as `handler_not_synchronous`, records that the
  completion finished and found the gate opened: the empty request returns without waiting for it. It reads and
  records no status either.
- Q8. `authorization_status_raw_cases` gives 0 through 4 in order: notDetermined, denied, authorized, provisional, ephemeral.
  `notification_setting_raw_cases`, `alert_style_raw_cases` and `show_previews_setting_raw_cases` give 0 through 2 in
  the case order in their respective declarations. The corresponding four `*_raw_init` probes record preservation
  of the unknown raw values as well as the named ones. The declaration uses open integer domains.
  `UNAuthorizationStatus` is imported from an open C enum so Swift clients can switch over its named cases with
  `@unknown default` as in the pinned first app (oracle run `apps/clean-architecture-swiftui/recorded-trees.json`).
  The other three use raw-value structs.
- Q9. `authorization_options_raw_cases` gives successive single bits starting at bit zero: badge, sound, alert, carPlay,
  criticalAlert, providesAppNotificationSettings, provisional, announcement, timeSensitive.
  `authorization_options_raw_init` records 0 for empty, 6 for alert and sound, and preservation of all bits of UInt.max.

### Rules for these probes

- **Nothing may change the app's stored authorization.** The oracle's device is kept between runs and the host is
  installed over the earlier one (`oracle/OracleHost/README.md`, `run.py`), so a stored answer would end
  the fresh state for every later run. No probe passes `provisional` to a request (D7). That option is only read for its raw value.
- The order of the probes is by id. The ids of Q6 and Q7 begin with `zz_request_`, so that the settings of Q4 are read before
  the first request of a run. The second and third run come after the first run's request. When the three agree, the golden also shows
  that an unanswered request leaves nothing behind; when they differ, the probe is quarantined.
- Each probe of Q4 to Q7 except `zz_request_z_empty_timing` and `_not_synchronous` records `authorizationStatus`
  before it does anything else. The other values are those of a fresh app only where that is `notDetermined`.
- Q7 was first executed after the Q4 and Q6 goldens existed. The empty-option probes have the last ids of all.
  `zz_request_z_empty_completion` and `_async` check for `notDetermined` before invoking authorization and record
  whether they attempted the request. `zz_request_z_empty_timing` and `_not_synchronous` ask from any state:
  their empty request names nothing to authorize, and by the Q7 goldens it leaves an undetermined state undetermined. That it leaves a
  decided state unchanged has not been observed.
- A prompt may stay on the screen over the host, and may make the application inactive for the probes that follow in the same
  launch. The total bounded run-loop waits in Q6 and Q7 are less than one second. The two `_not_synchronous` probes
  wait on semaphores: each returns as soon as its handler has run, and only a call that waits for its handler, or a
  handler that never runs, spends the bounds of 3 and 4 seconds, inside the host's limit of 10. No probe reads
  the application's state or takes a screenshot after a request. Whether a prompt is shown cannot be read through a public
  API of the app, so it is not recorded.
- The pending task of Q6 outlives its probe. It must not touch the recorder after the probe has returned: it writes to a box under
  a lock, and the probe reads the box.
- `UNNotificationSettings` is not `Sendable` (FirstAppInventory.md, U3): a handler copies the values it needs into
  `Sendable` ones.

### Probe coverage

The public probes and goldens cover Q1–Q9.
Both settings forms record the properties individually; a separate probe compares settings object identity,
equality and hashes. The holdout covers shared-object identity, delegate replacement and clearing, callback order,
settings equality, numeric raw-value initialization and option combinations.

## Compile probes

Each entry without a probe in `UserNotifications/FirstAppInventory` names one to be written here, `compile_...`, in closures
that are never called and with annotated types, as in the inventory.

- `compile_conformances_<Type>`: one generic constraint for each conformance listed, for `UNUserNotificationCenter` (6),
  `UNNotificationSettings` (9) and the three new enumerations (6 each).
- `compile_type_<Type>`: the metatype of the three enumerations and `UNNotificationCategory`.
- One for each other entry, named as its `compileProbe` says. A case is used as a value and as a pattern; `init(rawValue:)` and
  `rawValue` are typed `Int`. Forms with a completion handler are called with the handler typed; those where it is
  optional also without it, from a synchronous closure.
- `compile_UNUserNotificationCenterDelegate_didReceive_async` and `_willPresent_async`: an `NSObject` subclass that
  implements the `async` form. The oracle's Swift 6.2.4 compiler crashed when generating code for calls through the
  optional async requirements. The compile probes instead ask for the selectors of the async requirement and its
  subclass implementation. Both forms are optional Objective-C requirements on the target. ADR-0268 records
  the target's distinct-selector representation and its limitation.
- `compile_UNAuthorizationOptions_announcement` and `_timeSensitive`: deprecated in iOS 15.0, so a warning is expected on the oracle.

## Declaration choices

- The `async` forms of the center have no page of their own. The page of the completion form prints each as its second
  declaration, and the entry carries that URL. They are `nonisolated(nonsending)`, for the reason in FirstAppInventory.md.
- `init(coder:)` has a page under [settings]. `encode(with:)`, `supportsSecureCoding` and `copy(with:)` are the requirements of
  the listed protocols, so their entries cite the protocols' pages.
- The Objective-C names of the completion-handler methods and of `openSettingsFor` are the documented names.
  The async forms are Swift overloads with compiler-inferred Objective-C selectors. A target build with the
  same documented selector on both forms gave two selector-conflict diagnostics, so ADR-0268 keeps both
  optional Swift requirements and defers the shared selector to the delivery implementation.

## Not probed

- The concrete runtime class of the returned settings objects (the probes compare settings values, identity, and equality).

- The two async delegate compile probes record compilation only. Selector strings and whether a delegate
  implementing either spelling responds to the other selector would need to be recorded for delivery
  (ADR-0268).

- The answer of a person, `provisional`, and every state after them: a probe would end the fresh state of the oracle's device. An
  oracle run that removes the app, requests, answers and removes it again would settle it; the harness has no such run.
- Whether an unanswered request of one launch is still pending, shown again or forgotten in the next. Only the status seen by the later
  runs is recorded (Q6).
- Requests with option sets other than `[]` and `[.alert, .sound]`, including `.alert`, `.sound`, `.badge`, `.carPlay`,
  `.criticalAlert`, `.providesAppNotificationSettings`, `.announcement` and `.timeSensitive` individually, all other
  combinations, and unrecognized bits. Whether each answers at once, remains pending, gives an error, or changes the
  authorization state is unspecified. A future oracle run with disposable app authorization state is needed to explore
  these sets safely: entitlement requirements and immediate grants may cause behavior unlike Q6 or Q7.
- Several simultaneous nonempty unanswered requests and cancelling the task that waits for one.
