<!-- SPDX-License-Identifier: Apache-2.0 -->
# UserNotifications/LocalNotifications

Local notifications that an app schedules, lists, removes and receives inside one `nashi` session: content, triggers,
requests, authorization and its answer, delivery, and the delegate's calls. It continues the fresh-app fake of
[Center.md](Center.md), whose facts D1 to D12 and Q1 to Q9 stay in force and are cited here as `Center D6` and so on.

## Sources

Read 2026-12-23, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`N` is `https://developer.apple.com/documentation/usernotifications`, `C` is `N/unusernotificationcenter`,
`D` is `N/unusernotificationcenterdelegate`. Member pages not listed were read for their declaration, availability and
short description; each is the `url` of its entry.

| Tag | Page |
|---|---|
| [schedule] | N/scheduling-a-notification-locally-from-your-app |
| [handle] | N/handling-notifications-and-notification-related-actions |
| [asking] | N/asking-permission-to-use-notifications |
| [content] | N/unnotificationcontent, N/unmutablenotificationcontent and their property pages |
| [request] | N/unnotificationrequest, `/init(identifier:content:trigger:)`, `/content`, `/trigger` |
| [interval] | N/untimeintervalnotificationtrigger, `/init(timeinterval:repeats:)`, `/timeinterval`, `/nexttriggerdate()` |
| [calendar] | N/uncalendarnotificationtrigger, `/init(datematching:repeats:)`, `/datecomponents`, `/nexttriggerdate()` |
| [repeats] | N/unnotificationtrigger and `/repeats` |
| [sound] | N/unnotificationsound, `/default`, `/init(named:)`, N/unnotificationsoundname |
| [add] | C/add(_:withcompletionhandler:) |
| [lists] | C/getpendingnotificationrequests, C/getdeliverednotifications |
| [removal] | C/removependingnotificationrequests, C/removeallpendingnotificationrequests, C/removedeliverednotifications |
| [request-call] | C/requestauthorization(options:completionhandler:) |
| [present] | D/usernotificationcenter(_:willpresent:withcompletionhandler:) |
| [respond] | D/usernotificationcenter(_:didreceive:withcompletionhandler:) |
| [response] | N/unnotificationresponse and its property pages, N/unnotificationdefaultactionidentifier |
| [notification] | N/unnotification, `/date`, `/request` |
| [options] | N/unnotificationpresentationoptions and its members |

## Scope and ownership

Owned here and transcribed whole (`api-docs`): `UNNotificationContent`, `UNMutableNotificationContent`,
`UNNotificationRequest`, `UNNotificationTrigger`, `UNTimeIntervalNotificationTrigger`, `UNCalendarNotificationTrigger`,
`UNNotificationSound`, `UNNotificationSoundName`, `UNNotification`, `UNNotificationResponse`,
`UNNotificationPresentationOptions` and the two action identifier constants. The entries that stood under the name
`UserNotifications/Notification` moved here. The center and its delegate stay with `UserNotifications/Center`; their
scheduling, delivery and authorization members are specified here.

Implemented: of the content, `title`, `subtitle`, `body`, `badge`, `sound`, `userInfo`, copying; the request; both
triggers; `default` and `init(named:)` sounds with their name type; notification and response; the presentation options;
`add`, the pending and delivered lists and their removals; authorization with every named option; the four settings
effects below; the delegate's `willPresent` and `didReceive`. Everything else is named in
[the gaps file](../../known-gaps/UserNotifications/LocalNotifications.md).

The code stands in `Sources/UserNotifications/LocalNotifications.swift` (or more files of its own); the center file only
forwards to it, one line per member.

## Documented behavior

### Content, request, triggers

- L1. `UNMutableNotificationContent` is the editable content of a local notification; apps do not create
  `UNNotificationContent` themselves [content].
- L2. `title`, `subtitle` and `body` are the alert's texts, ignored by the system without alert authorization. In the
  body `%%` stands for a percent sign and other printf-style escapes are stripped for display [content]. Whether the
  stored property keeps the text as assigned is Q-C2.
- L3. `badge` is an optional `NSNumber`: 0 removes the icon's badge, a positive number shows it, nil leaves it. It is
  ignored without badge authorization [content].
- L4. `sound` is the sound at delivery, ignored without sound authorization. `default` is the default sound;
  `init(named:)` names a file in the container's `Library/Sounds`, a group container's, or the main bundle [sound].
- L5. `userInfo` holds the app's own data, with property-list keys [content].
- L6. A request is an identifier, content and an optional trigger; no trigger delivers right away [request] [add].
- L7. A request whose identifier equals a pending one replaces it. One equal to a delivered notification alerts again,
  replaces the old notification and puts the new one at the top of the list [request].
- L8. A time interval trigger fires after `timeInterval` seconds, which must be above 0, and at least 60 when it repeats.
  `timeInterval` keeps the value given; it does not count down [interval].
- L9. A calendar trigger fires at the date and time that match the given components; only the relevant ones are given
  [calendar] [schedule].
- L10. A repeating trigger is scheduled again after each delivery until its request is removed [repeats] [interval].
- L11. `nextTriggerDate()` is the next date at which the trigger's condition is met [interval] [calendar].

### Center

- L12. `add` schedules local notifications, may be called from any thread, and its handler may run on a background
  thread. An error arrives through the handler or is thrown [add].
- L13. The pending list holds the requests not yet delivered; the delivered list holds the notifications still in
  Notification Center. Both handlers may run on a background thread [lists].
- L14. Removals are asynchronous. Removing a pending identifier whose non-repeating trigger has already fired does
  nothing; removing delivered identifiers that are not shown does nothing [removal].
- L15. The center handles requests one after another in the order made (Center D3), so a list asked for after an add or
  removal reflects it.

### Authorization

- L16. The first request prompts the person; the answer is stored and later requests do not prompt [request-call].
- L17. With `provisional` there is no prompt: authorization is granted at once, the status is `provisional`, and
  notifications arrive quietly, without sound or banner, only in Notification Center's history [asking].
- L18. The person can change the decision later in Settings [request-call] [asking].

### Delivery and delegate

- L19. When the app is in the foreground, a notification goes to the delegate's `willPresent`, whose handler says how to
  present it. Without that method the result is that of no options. Without any delegate the system uses the
  notification's own options [present] [handle].
- L20. `list` puts the notification in Notification Center, `banner` shows a banner, `sound` plays the sound, `badge`
  applies the badge; `alert` is deprecated since iOS 14 [options].
- L21. When the person opens the app from a notification, `didReceive` gets a response whose `actionIdentifier` is
  `UNNotificationDefaultActionIdentifier` and whose `notification` is the delivered one; the handler must be called
  [respond] [response] [handle].
- L22. A notification carries its request (for a local one, a copy of the app's) and its delivery date [notification].
- L23. Both delegate methods exist in a completion-handler form and an `async` form [present] [respond].

## Nashi's own interface

No Apple behavior is defined by these; they are the way PROMPT.md §8 injects a person and time.

- N1. `nashi permission notifications grant|deny` acts on the latest session (`--session` selects another). It records the
  person's answer in the app. A request waiting at that moment is answered with it; without one, the next request that
  would prompt receives it at once, and the status stays `notDetermined` until then. On an app that already has a decision
  it replaces the decision (L18). A recorded answer and a decision survive a relaunch with the same data container (L16).
  `reset` and other services are not supported and say so.
- N2. `nashi clock advance <seconds>` moves the notification clock of the session by a finite positive amount of at most
  366 days and returns
  after every notification due by the new time has been delivered in order of due time, and its delegate calls made.
- N3. The notification clock in a `nashi` session starts at the launch time and moves only by N2. In a process without a
  session it follows real time, so a probe or test sees a short interval fire. `Date()` is not changed by either. Triggers'
  `nextTriggerDate()`, due times and `UNNotification.date` use this clock. A repeating request fires once for each period
  that an advance passes. `clock`, `clock set` and `clock mode` are not supported.
- N4. `nashi notification tap <identifier>` taps the notification that was presented with that request identifier: the app
  comes to the foreground if it is in the background, and `didReceive` is called (L21). A notification is tappable if it
  was delivered while the app was in the background, without a delegate, or with `banner`, `list` or `alert` among the
  options. Any other identifier is an error of the command. Tapping removes nothing from the delivered list; only the
  removal calls do, which is a choice of Nashi (see Not probed).
- N5. The app is in the foreground unless `nashi lifecycle background` has moved it off.

## The target

- The pending request holds a copy of the content as it was at `add` (L22); changing the mutable content afterwards does
  not change it.
- `requestAuthorization`, both forms: an empty set keeps Center Q7. A set of named options that contains `provisional`,
  in an undetermined state, returns true at once and sets `provisional` (L17). Any other set of named options waits for N1
  in an undetermined state (Center Q6 is unchanged while nobody answers), and after a decision returns it at once without
  asking. Grant returns `(true, nil)` and `authorized`; deny returns `(false, nil)` and `denied`. All waiting requests are
  answered by one answer. Unrecognized bits trap, as does a request without `provisional` in the `provisional` state.
- Settings after grant or deny: `authorizationStatus` as above. `alertSetting`, `badgeSetting` and `soundSetting` are
  `enabled` after grant and `disabled` after deny when the answered request asked for that option, and `notSupported`
  when it did not (Center D9). `providesAppNotificationSettings` says whether that option was asked for.
  `carPlaySetting`, `criticalAlertSetting`, `announcementSetting` and `timeSensitiveSetting` are `notSupported` when not
  asked for; `criticalAlertSetting` also when asked for, since the app has no entitlement. `notificationCenterSetting` is
  `enabled` after grant and after provisional (Center D8, L17). Every other property in a decided or provisional state,
  and every one of these cases not listed, traps with its name. The fresh state keeps Center Q4.
- Delivery: a request that is due becomes a notification dated by its due time on the notification clock. A
  non-repeating one leaves the pending list. In the foreground with a delegate that implements `willPresent` (either
  form, L23; the completion-handler form is asked first), the delegate is called on the main thread and the chosen
  options decide: `list`, `banner` or `alert` puts it in the delivered list. `badge` alone does not (Q-D6).
  With a delegate lacking the method, or without a delegate, it is not listed. In the background it is listed and no
  method is called. Calls are made one at a time, the next after the handler of the one before (Nashi's choice).
  Nothing is drawn or played, and no icon changes. A denied app receives nothing and its delegate is not called (L16);
  `add` still reports no error (not observed). Before any decision and with provisional authorization, delivery is as
  when authorized.
- A request whose identifier equals a pending one replaces it and goes to the end of the pending list. A delivered
  one of the same identifier is replaced when the new one is listed. A request with an empty identifier is not kept.
  A non-repeating calendar trigger with no next
  date is not kept, and `add` reports no error. For a repeating one the target follows the golden of
  `add_past_repeating_calendar_date` (Q-A3): a request listed there stays pending and is never delivered. One
  whose dates run out after a delivery stays pending in the same way (not probed).
- Pending requests and delivered notifications do not outlast the app's process (Nashi's choice).
- A request with an interval of 0 or less, or a repeating one under 60, traps with the initializer's name (Q-T1,
  "Ended the process"). A NaN interval traps as well; an infinite one is accepted and never fires.
- ADR-0268 must be settled for delivery: a conforming delegate written with either spelling is called.

## Session files and socket (version 1)

Nashi's own interface between the `nashi` command and the app (N1 to N4).

- `<session>/notification-clock`: the sum of all advances in seconds, a decimal number and a newline. The clock is the
  modification time of the link `<session>/app`, which is the launch, plus that sum. Without the file the sum is 0.
- `<container>/Library/org.nashi.notification-answer`: `grant` or `deny` and a newline, the person's answer no
  request has received. The command writes it; the app removes it when it applies it.
- `<container>/Library/org.nashi.notification-authorization`: the status's raw value, a space, the raw value of the
  options asked for, and a newline. The app writes it.
- `<session>/notifications.sock`: a Unix stream socket, made when the app first asks for the current center. A
  request is one byte, `s` (read the files, deliver what is due, answer when the delegate calls are over), `f` (is the
  notification tappable) or `t` (tap it), then for `f` and `t` the identifier in UTF-8, ended by closing the sending
  side. The reply is the byte 0, or the byte 1 and a diagnostic. Where the app has made no socket, `permission` and
  `clock` only write their files.

## Answered by the oracle

Each cites its public probe; the recordings are of an authorized app (below).

- Q-C1: the three texts are empty, `badge`, `sound` and `targetContentIdentifier` nil, `userInfo` empty
  (`content_default_texts`, `content_default_optionals`); `launchImageName` is empty and `relevanceScore` 0
  (`content_default_launch_and_relevance`).
- Q-C2: texts read back as assigned, escapes included (`content_percent_escapes`, `content_text_readback`).
- Q-C3: nested values and number keys read back (`content_userinfo_nested`, `content_userinfo_scalar_types`,
  `pending_returned_objects`).
- Q-C4, Q-C5: `copy()` gives the immutable class and `mutableCopy()` the mutable one, both equal; a request holds an
  equal immutable copy (`content_copies`, `request_holds_content`, `request_after_content_mutation`). Equally built
  values are equal with equal hashes; `default` is a new object each time and the content holds the one given
  (`content_equality`, `request_equality`, `trigger_equality`, `sound_default_identity`, `sound_named_absent_file`).
- Q-S1: `action_identifier_strings`, `presentation_option_raw_values` (badge 1, sound 2, alert 4, list 8, banner 16),
  `sound_name_raw_values`.
- Q-T2: the date is now plus the interval at each call, also for a pending request (`interval_next_date_unscheduled`,
  `interval_next_date_pending`).
- Q-T3: the date is later than the call (`calendar_current_second`); empty components and a past full date give nil
  (`calendar_empty_components`, `calendar_full_date_past`); 30 February gives 1 March (`calendar_impossible_date`).
  29 February gives 1 March at the hour, minute and second of the call (`calendar_next_leap_day`); Foundation's
  `.nextTimePreservingSmallerComponents` gives these results.
  Nanoseconds are kept, and a missing calendar or zone is the current one (`calendar_nanosecond_field`,
  `calendar_without_calendar_or_zone`, `calendar_zone_without_calendar`).
- Q-A1 to Q-A3: `add` reports no error; the pending list is in the order of adding (`add_future_request`,
  `pending_order`, `pending_same_identifier`); an empty identifier and a past
  calendar date of a non-repeating trigger are not listed
  (`pending_empty_identifier`, `add_past_calendar_date`). A repeating trigger with no next date is listed as pending
  and never delivered (`add_past_repeating_calendar_date`). The pending handler runs off the main thread
  (`pending_handler_thread_and_timing`).
- Q-D1 to Q-D5: `willPresent` runs on the main thread after the request has left the pending list
  (`present_after_interval`, `present_without_trigger`); `list`, `banner` and `alert` list the notification, no
  options, `sound`, a delegate without the method and no delegate do not (`delivered_with_list`,
  `delivered_with_banner`, `delivered_with_alert`, `delivered_with_no_options`, `delivered_with_sound`,
  `delivered_delegate_without_method`, `delivered_without_delegate`). The last contradicts L19, by which the system
  uses the notification's own options. The `async` form is called (`present_async_delegate`); a delivered identifier
  added again replaces the entry (`delivered_replacement_by_identifier`).
- Q-D6, Q-D7: an answer of `badge` alone does not list the notification (`delivered_with_badge_only`). With an empty
  identifier and nil trigger `add` reports no error, `willPresent` is not called, and both lists stay empty
  (`present_empty_identifier`).

## Unspecified: confirm with a probe

Rules for probes: those of [Center.md](Center.md) hold. No probe requests authorization or changes it. A probe that adds
a request removes all pending requests and delivered notifications before it returns, and records no
`authorizationStatus` value, which is what the device has stored (R67). Tapping, a person's
answer and the background state cannot be probed. At most 80 public probes, compile probes included; the compile probes
are one per type, `compile_<Type>`, as the entries name them (the types, members and conformances of the type together;
deprecated members give a warning).

Values:

- Q-C1. Defaults of a new mutable content: each string empty or not; `badge`, `sound`, `targetContentIdentifier` nil or
  not; `userInfo` empty; `launchImageName` (its page speaks of nil for a non-optional string); `relevanceScore`.
- Q-C2. Whether `title`, `subtitle`, `body` read back exactly, also with `%%` and `%d`.
- Q-C3. `userInfo` with nested arrays, dictionaries, `Int`, `Bool`, `Double`, `Data`, `Date`: values and dynamic types
  read back from the content, and from a pending request. What a non-property-list value does at `add` (error domain and
  code, silent loss, or end of process).
- Q-C4. `copy()` and `mutableCopy()` of both content classes: class of the result, identity, equality; whether
  `request.content` is the object passed in, and its class; whether later mutation shows in the request.
- Q-C5. Equality and hash of two equally built contents, sounds, triggers and requests; `default` identity across calls;
  whether `init(named:)` of an absent file yields a sound; equality of sounds with equal and different names.
- Q-S1. The strings of the two action identifier constants. The raw values of the five presentation options, the union
  of all, `init(rawValue:)` with unknown bits. `UNNotificationSoundName`'s raw value from both initializers.

Triggers:

- Q-T1. An interval of 0, negative, and a repeating 59: a trigger object, or the end of the process (record only that
  it ended, R66, with 0.001 and a repeating 60 as the bounding probes).
- Q-T2. `nextTriggerDate()` of an unscheduled interval trigger: nil or about now + interval; on a second call later,
  same date or moved. The same for the trigger read back from a pending request, repeating or not.
- Q-T3. `nextTriggerDate()` of calendar triggers with a fixed calendar and time zone, recorded as components or as a
  difference from a date computed in the probe, never as a wall-clock value: hour and minute; weekday; a full date in the
  past (nil or a date); a full date far in the future (the exact date); day 31; 29 February; an impossible date; empty
  components; a nanosecond. Whether it is strictly later than now or may equal the current second; how components
  without `calendar` or `timeZone` are read; whether `dateComponents` returns them unchanged.

Center, in an app without authorization:

- Q-A1. `add` with a future trigger: no error, or which error domain and code; whether the request is then pending; the
  status afterwards. The same for nil trigger.
- Q-A2. Pending list after adding several (order: by adding, by due time, or neither), after adding the same identifier
  again (count, content, position), after removing one, an unknown one, and all; an empty identifier; the class of the
  returned content and trigger. Both forms, their threads, and whether the completion form returns before its handler.
- Q-A3. A calendar trigger wholly in the past, repeating or not: an error from `add`, or success, and whether it is then
  pending or delivered.
- Q-D1. With a delegate and nil trigger, and with a 1 second trigger (bounded wait): whether `willPresent` is called at
  all without authorization; if so the thread, the request's identifier, content and trigger, `date` relative to the add,
  and whether the request is still pending during the call.
- Q-D2. For the same, whether the delivered list holds it after the handler gets no options, `list`, `banner`, `alert`,
  `sound`; with a delegate lacking `willPresent`; with no delegate. Removal from the delivered list by identifier and all.
- Q-D3. Whether a delivered identifier added again replaces the old entry (L7) and its place in a list of two.
- Q-D4. Whether a nil-trigger request is ever seen in the pending list.
- Q-D5. Whether a delegate with the `async` form of `willPresent` is called the same way.
- Q-D6. Whether the delivered list holds a notification whose `willPresent` answer is `badge` alone.
- Q-D7. With an empty identifier and nil trigger: whether `willPresent` is called, and what the delivered and pending
  lists hold.

If delivery or `add` needs authorization on the oracle, the goldens of Q-A and Q-D record the refusal, and the target
follows them for the undetermined and denied states; its behavior once authorized is then what L12 to L23 say.

## Not probed

- Everything after a person's answer: the settings values, the returned `error`, delivery when authorized, when denied,
  or provisional, and a tap. Settling them needs an oracle run that installs the app anew, answers the prompt and removes
  it, which the harness does not have. The choices above that rest on no observation: the settings listed under The
  target (from the meanings in Center D9), `(false, nil)` on deny, one firing per period of a repeating request, keeping a
  tapped notification in the delivered list, and delivering nothing to a denied app.
- Background delivery, banners, sounds and the icon badge.

## Ended the process

Source: the oracle run of request 001798077275436-00790079. Public probes, now discarded, ended the host process.

- `UNTimeIntervalNotificationTrigger(timeInterval:repeats:)` raises `NSInternalInconsistencyException` for an interval of
  0 or -5 without repetition ("time interval must be greater than 0") and for a repeating 59 ("time interval must be at
  least 60 if repeating"). Precondition: the interval is above 0, and at least 60 when repeating. `interval_tiny` (0.001)
  and `interval_repeating_minimum` (60) are the bounding probes. This answers Q-T1.
- `add(_:withCompletionHandler:)` on the center, with a request (interval trigger of 300 seconds) whose content's
  `userInfo` holds an `NSObject` value beside a string, raises `NSInvalidArgumentException` while encoding the request.
  Precondition: every object in `userInfo` can be securely encoded. `request_with_non_property_list_userinfo` stops
  before the call, and `pending_returned_objects` adds property-list values. This answers that part of Q-C3.

## The state of the oracle's app

The goldens of 2026-12-23 that recorded the authorization status held 2, `authorized`. The device kept an authorization
that no probe of this area requested. So what the goldens record for Q-A1 to Q-A3 and Q-D1 to Q-D5 is the behavior of an
authorized app. The behavior in the undetermined and denied states is not observed: the sentences above that take it
from these answers have no source. The status is state of the host (R67), so the probes no longer record it;
`add_future_request` records only whether it is the same before and after.

## Probe coverage

The area has 77 public probes, 13 of them compile probes. `delivered_replacement_by_identifier` asks the replacement
half of Q-D3. The place of a replaced entry in a list of two is not asked: the three runs of the
probe that recorded it did not agree. The holdout covers content defaults, stored texts and `userInfo`,
copies, equality, sound names and identifier constants, presentation option arithmetic, interval and calendar triggers,
adding, listing and removing requests in both call forms, and delivery with and without a delegate method.
