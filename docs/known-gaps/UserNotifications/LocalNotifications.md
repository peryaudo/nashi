<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UserNotifications/LocalNotifications

The memo is `docs/spec/UserNotifications/LocalNotifications.md`.

## Declared, traps

- Of `UNNotificationContent` and `UNMutableNotificationContent`: `categoryIdentifier`, `threadIdentifier`,
  `filterCriteria`, `summaryArgument`,
  `summaryArgumentCount`, `init(coder:)`, `encode(with:)`, `supportsSecureCoding`.
- `init(coder:)`, `encode(with:)`, `supportsSecureCoding` of the request, trigger, sound, notification and response.
- `UNNotificationSound`: `defaultCritical`, `defaultCriticalSound(withAudioVolume:)`, `criticalSoundNamed(_:)`,
  `criticalSoundNamed(_:withAudioVolume:)`, `defaultRingtone`, `ringtoneSoundNamed(_:)`.

## Not declared

Each has an `api-docs` entry under an area name that no item owns.

- `attachments` and `UNNotificationAttachment` (`UserNotifications/Attachment`).
- `interruptionLevel` and `UNNotificationInterruptionLevel` (`UserNotifications/InterruptionLevel`).
- `updating(from:)` (`UserNotifications/ContentProviding`).
- `UNNotificationResponse.targetScene`, which needs UIKit's `UIScene` (`UserNotifications/TargetScene`).
- `UNCalendarNotificationTrigger.init(dateMatchingComponents:repeats:)` (`UserNotifications/LegacyInitializers`).
- Without entries: `appEntityIdentifiers` (iOS 27), `NSString.localizedUserNotificationString(forKey:arguments:)`,
  `UNLocationNotificationTrigger`, `UNPushNotificationTrigger`, `UNTextInputNotificationResponse`,
  `UNNotificationAction`, the members of `UNNotificationCategory`, `UNError` and `UNErrorDomain`. An `add` that the
  oracle refuses still gives an `NSError` of the recorded domain and code.

## Center members outside this area

`setNotificationCategories(_:)`, both forms of reading the categories, both forms of `setBadgeCount`,
`supportsContentExtensions`, and the settings' archiving and copying members keep trapping. The delegate's
`openSettingsFor` is never called.

## Behavior

- Pending requests and delivered notifications do not outlast the app's process.
- A foreground delegate that never calls its handler holds back the later deliveries.
- No banner or list is drawn, no sound is played and no icon badge changes; `UIApplication.applicationIconBadgeNumber`
  is not connected. Custom sound files are not looked up.
- Only the default action exists: no custom or dismiss action is ever delivered. Remote notifications are not delivered.
- `nashi permission ... reset`, other services, `nashi clock` without an argument, `clock set` and `clock mode` are
  not supported. The virtual clock moves notifications only; timers and animations are not moved by it.
- Settings properties that the memo does not list trap once authorization is decided or provisional.
- A request with unrecognized option bits, or without `provisional` while the status is `provisional`, traps.

## Public probes left failing

- 24 probes record `authorizationStatus` 2, the state of the oracle's app, where a fresh app, which
  `UserNotifications/Center` records and Nashi is, reads 0. Their other records match. They are `add_future_request`,
  `add_past_calendar_date`, `add_without_trigger`, `async_add_and_pending`, `delivered_delegate_without_method`,
  `delivered_removal`, `delivered_replacement_by_identifier`, `delivered_with_alert`, `delivered_with_banner`,
  `delivered_with_list`, `delivered_with_no_options`, `delivered_with_sound`, `delivered_without_delegate`,
  `interval_next_date_pending`, `pending_empty_identifier`, `pending_handler_thread_and_timing`, `pending_order`,
  `pending_removal_by_identifier`, `pending_removal_of_all`, `pending_returned_objects`, `pending_same_identifier`,
  `present_after_interval`, `present_async_delegate`, `present_without_trigger`.
- `calendar_next_leap_day` records the hour of the oracle's run, so it matches only at that hour of the day.
