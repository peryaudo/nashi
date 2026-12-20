<!-- SPDX-License-Identifier: Apache-2.0 -->
# UserNotifications/Center

Spec memo for `UNUserNotificationCenter` as the fake that PROMPT.md §8 L6 allows: what an app gets that is freshly
installed and whose person has answered nothing. No oracle has run for this memo. What the pages leave open is listed under
"Unspecified: confirm with a probe", and no answer is assumed. The declarations the first app needed, their compile probes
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
- A request for authorization without `provisional` stays without an answer: there is no person and no prompt. The `async` call
  stays suspended, the handler is not called, and the status remains as Q6 records. Answering at once with
  `false`, with `true` or with an error would be an arbitrary value (PROMPT.md §2.3.2), since D6 puts the answer after the person's.
- Answers given through `nashi` (§8 L6) are not part of this item. So a request with `provisional`, which D7 answers without a
  person, traps. A request whose options Q7 shows to be answered without a prompt traps too, unless a golden gives the answer.

## Unspecified: confirm with a probe

The rules for the probes follow the list.

- Q1. Is `current()` the same object on every call (`===`), and on a background thread? Open answers: same; equal only; different.
- Q2. `delegate` of the shared center before anything assigned it: `nil` or an object. The probe host must not have assigned it.
  After assigning an object: is the same object read back? After `nil`: `nil`? After the last strong
  reference to the delegate goes away: `nil`, as D2 implies? Each probe sets `delegate` back to `nil`.
- Q3. `getNotificationSettings`: is the handler called before the call returns, or only later? Does it run on the
  main thread when the call was made there? Do three calls in a row give their handlers in call order (D3)? Each handler notes its
  number under a lock and the probe records the list.
- Q4. Every property of the settings of a fresh app, each under a key of its own, by case name and by raw value:
  `authorizationStatus`, `notificationCenterSetting`, `lockScreenSetting`, `carPlaySetting`, `alertSetting`, `badgeSetting`,
  `soundSetting`, `criticalAlertSetting`, `announcementSetting`, `scheduledDeliverySetting`, `timeSensitiveSetting`,
  `directMessagesSetting`, `alertStyle`, `showPreviewsSetting`, `providesAppNotificationSettings`. No rule generates these, so the
  fifteen are to be recorded whole (R68). For each setting the open answers are its three cases; for
  `authorizationStatus` any answer but `notDetermined` means that the app was not fresh.
- Q5. Does `notificationSettings()` give the same fifteen values as the handler form? Do two calls give the
  same object, equal objects (`==`), or unequal ones, and are their hashes equal?
- Q6. `requestAuthorization(options: [.alert, .sound])` in a fresh app that nobody answers: after a bounded wait,
  is the call pending, or did it give `true`, `false` or an error? If an error, its domain and code. While it is pending: does
  `getNotificationSettings` answer at all (D3 could hold it back behind the request), and is the status
  still `notDetermined`? Record "answered" apart from the status. The same for the completion form, with whether its handler ran.
- Q7. The same with the empty option set, which is the default argument: pending like Q6, or answered at once, and with what? No
  page says whether a request for nothing prompts.
- Q8. The raw values. No page gives a number. For `UNAuthorizationStatus`, `UNNotificationSetting`, `UNAlertStyle` and
  `UNShowPreviewsSetting`: `rawValue` of every case, and `init(rawValue:)` at -1 to 5 and at 10, recording for each input `nil`
  or the case, and the `rawValue` read back. The answers to tell apart for a number without a case are `nil` and a value that
  keeps the number; the app's own tests pass 10 for the status.
- Q9. `rawValue` of all nine members of `UNAuthorizationOptions`, recorded whole, the two deprecated ones included; the
  `rawValue` of `[]`, of `[.alert, .sound]`, and of `init(rawValue:)` at 0 and at `UInt.max`, to see whether unknown bits are kept.

### Rules for these probes

- **Nothing may change the app's stored authorization.** The oracle's device is kept between runs and the host is
  installed over the earlier one (`oracle/OracleHost/README.md`, `run.py`), so a stored answer would end
  the fresh state for every later run. No probe passes `provisional` to a request (D7). That option is only read for its raw value.
- The order of the probes is by id. The ids of Q6 and Q7 begin with `zz_request_`, so that the settings of Q4 are read before
  the first request of a run. The second and third run come after the first run's request. When the three agree, the golden also shows
  that an unanswered request leaves nothing behind; when they differ, the probe is quarantined.
- Each probe of Q4 to Q7 records `authorizationStatus` before it does anything else. The other values are those of a fresh app only
  where that is `notDetermined`.
- Q7 is the riskier of the two: an empty request that is granted at once would be stored. It is asked for the first time
  only once Q4 and Q6 have goldens, with the last id of all, and never together with them.
- A prompt may stay on the screen over the host, and may make the application inactive for the probes that follow in the same
  launch. The total bounded run-loop waits in Q6 and Q7 are less than one second. No probe reads
  the application's state or takes a screenshot after a request. Whether a prompt is shown cannot be read through a public
  API of the app, so it is not recorded.
- The pending task of Q6 outlives its probe. It must not touch the recorder after the probe has returned: it writes to a box under
  a lock, and the probe reads the box.
- `UNNotificationSettings` is not `Sendable` (FirstAppInventory.md, U3): a handler copies the values it needs into
  `Sendable` ones.

### Probe coverage

The public probes cover Q1–Q6 and Q8–Q9. The empty request of Q7 is deferred until the safe oracle step described
above. Both settings forms record the properties individually; a separate probe compares settings object identity,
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
  implements the `async` form. They are expected to fail on the target, where the form is not declared (gaps file).
  The oracle's Swift 6.2.4 compiler crashed when generating code for calls through the optional async requirements.
  The compile probes instead ask for the selectors of the async requirement and its subclass implementation.
- `compile_UNAuthorizationOptions_announcement` and `_timeSensitive`: deprecated in iOS 15.0, so a warning is expected on the oracle.

## Declaration choices

- The `async` forms of the center have no page of their own. The page of the completion form prints each as its second
  declaration, and the entry carries that URL. They are `nonisolated(nonsending)`, for the reason in FirstAppInventory.md.
- `init(coder:)` has a page under [settings]. `encode(with:)`, `supportsSecureCoding` and `copy(with:)` are the requirements of
  the listed protocols, so their entries cite the protocols' pages.
- The Objective-C name of the `openSettingsFor` method is the one its own page gives for Objective-C.

## Not probed

- The answer of a person, `provisional`, and every state after them: a probe would end the fresh state of the oracle's device. An
  oracle run that removes the app, requests, answers and removes it again would settle it; the harness has no such run.
- Whether an unanswered request of one launch is still pending, shown again or forgotten in the next. Only the status seen by the later
  runs is recorded (Q6).
- Several unanswered requests at once, and cancelling the task that waits for one.
