<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UserNotifications/Center

What the area leaves out. The memo is `docs/spec/UserNotifications/Center.md`. `api-docs/UserNotifications.json` holds every
member that the pages of the area's types list, read on 2026-12-19. The area is a fake (PROMPT.md §8 L6) of an app that
nobody has answered.

## Declared, not implemented

`UserNotifications/LocalNotifications` now specifies scheduling, delivery, the delegate's calls and the person's answer
([its memo](../../spec/UserNotifications/LocalNotifications.md), [its gaps](LocalNotifications.md)); the lists below
describe this area without it.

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
  Both request forms trap through `nashiUnimplemented` for these sets, which await oracle experiments with disposable authorization state.
- A request with `provisional` traps. Apple's system grants it without a prompt
  (https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications), and the state after it is
  not specified here, because asking the oracle would end the fresh state of its device.

## Delegate selector representation

Both async delegate methods are declared as optional Objective-C requirements and their compile probes pass.
The Swift compiler infers different Objective-C selectors for the async forms, since declaring the same
selector twice fails the build. Shared selector identity and dispatch between the two spellings await
delivery (ADR-0268). This center fake calls neither.

## Not declared

- Everything of `UNNotificationCategory` but its name. It belongs to `UserNotifications/Category`, for which no item is queued.
- `UNError`, its codes and `UNErrorDomain`, which the page of the center lists under its errors. They are types of their own and no
  entry exists.
