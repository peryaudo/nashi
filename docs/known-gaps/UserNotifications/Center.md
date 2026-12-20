<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UserNotifications/Center

What the area leaves out. The memo is `docs/spec/UserNotifications/Center.md`. `api-docs/UserNotifications.json` holds every
member that the pages of the area's types list, read on 2026-12-19. The area is a fake (PROMPT.md §8 L6) of an app that
nobody has answered.

## Declared, not implemented

Outside the goal of the area; each traps through `nashiUnimplemented`.

- Scheduling: `add(_:withCompletionHandler:)`, `add(_:)`, `getPendingNotificationRequests(completionHandler:)`,
  `pendingNotificationRequests()`, `removePendingNotificationRequests(withIdentifiers:)`,
  `removeAllPendingNotificationRequests()`.
- Delivery: `getDeliveredNotifications(completionHandler:)`, `deliveredNotifications()`,
  `removeDeliveredNotifications(withIdentifiers:)`, `removeAllDeliveredNotifications()`. The center calls no method of its
  delegate: nothing is delivered, and nobody responds or opens the settings. The Objective-C bridge of
  `UNNotificationPresentationOptions` traps as well.
- Categories: `setNotificationCategories(_:)`, `getNotificationCategories(completionHandler:)`, `notificationCategories()`.
- The badge: `setBadgeCount(_:withCompletionHandler:)`, `setBadgeCount(_:)`.
- `supportsContentExtensions`.
- Of `UNNotificationSettings`: `init(coder:)`, `encode(with:)`, `supportsSecureCoding`, `copy(with:)`.

## Authorization

- A request with exactly `[.alert, .sound]` stays unanswered: the target has no prompt, and `nashi` has no way yet to give the person's answer.
- An empty request answers false without error, leaving authorization undetermined (Q7 in the memo).
- All other option sets have unspecified outcomes, including each individual nonempty option, other combinations, and unknown bits.
  These are outside the fake's observed behavior and await oracle experiments with disposable authorization state.
- A request with `provisional` traps. Apple's system grants it without a prompt
  (https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications), and the state after it is
  not specified here, because asking the oracle would end the fresh state of its device.

## Not declared

- The `async` forms of the two delegate methods, `userNotificationCenter(_:didReceive:)` and
  `userNotificationCenter(_:willPresent:)`. They stand for the same Objective-C methods as the forms with a completion handler, and a
  Swift `@objc` protocol cannot declare one selector twice. The compile probes
  `compile_UNUserNotificationCenterDelegate_didReceive_async` and
  `compile_UNUserNotificationCenterDelegate_willPresent_async` wait for support for these imported async
  requirements. A delegate written with these forms is not recognized as implementing the requirement.
- Everything of `UNNotificationCategory` but its name. It belongs to `UserNotifications/Category`, for which no item is queued.
- `UNError`, its codes and `UNErrorDomain`, which the page of the center lists under its errors. They are types of their own and no
  entry exists.
