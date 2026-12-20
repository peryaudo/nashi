<!-- SPDX-License-Identifier: Apache-2.0 -->
# UserNotifications/FirstAppInventory

Spec memo for the symbols of `UserNotifications` that the first app uses
([first-app.md](../../first-app.md)). It is a baseline item (PROMPT.md §7.6): it records declarations and
compile probes, and nothing under `Sources/`. `UserNotifications/FirstAppDeclarations` declares what is
recorded here; `UserNotifications/Center` gives the notification center its behavior.

## Sources

Fetched 2026-12-19 from developer.apple.com (the JSON form of each reference page), more than one second
apart. Every entry of `api-docs/UserNotifications.json` carries the URL of its own page; the pages below
are the types, and the methods this memo cites.

| Tag | Page |
|---|---|
| [center] | https://developer.apple.com/documentation/usernotifications/unusernotificationcenter |
| [current] | https://developer.apple.com/documentation/usernotifications/unusernotificationcenter/current() |
| [delegate] | https://developer.apple.com/documentation/usernotifications/unusernotificationcenter/delegate |
| [settings-call] | https://developer.apple.com/documentation/usernotifications/unusernotificationcenter/getnotificationsettings(completionhandler:) |
| [request-call] | https://developer.apple.com/documentation/usernotifications/unusernotificationcenter/requestauthorization(options:completionhandler:) |
| [delegate-type] | https://developer.apple.com/documentation/usernotifications/unusernotificationcenterdelegate |
| [respond] | https://developer.apple.com/documentation/usernotifications/unusernotificationcenterdelegate/usernotificationcenter(_:didreceive:withcompletionhandler:) |
| [present] | https://developer.apple.com/documentation/usernotifications/unusernotificationcenterdelegate/usernotificationcenter(_:willpresent:withcompletionhandler:) |
| [settings] | https://developer.apple.com/documentation/usernotifications/unnotificationsettings |
| [status-prop] | https://developer.apple.com/documentation/usernotifications/unnotificationsettings/authorizationstatus |
| [status] | https://developer.apple.com/documentation/usernotifications/unauthorizationstatus |
| [options] | https://developer.apple.com/documentation/usernotifications/unauthorizationoptions |
| [presentation] | https://developer.apple.com/documentation/usernotifications/unnotificationpresentationoptions |
| [notification] | https://developer.apple.com/documentation/usernotifications/unnotification |
| [response] | https://developer.apple.com/documentation/usernotifications/unnotificationresponse |
| [request] | https://developer.apple.com/documentation/usernotifications/unnotificationrequest |
| [content] | https://developer.apple.com/documentation/usernotifications/unnotificationcontent |
| [userInfo] | https://developer.apple.com/documentation/usernotifications/unnotificationcontent/userinfo |

## Scope and owners

Sixty entries, each under the area that owns its type (ADR-0186). The compile probes are all in
`UserNotifications/FirstAppInventory`, which owns no type.

| Owner | Types |
|---|---|
| `UserNotifications/Center` | `UNUserNotificationCenter`, `UNUserNotificationCenterDelegate`, `UNNotificationSettings`, `UNAuthorizationStatus`, `UNAuthorizationOptions` |
| `UserNotifications/Notification` | `UNNotification`, `UNNotificationRequest`, `UNNotificationContent`, `UNNotificationResponse`, `UNNotificationPresentationOptions` |

`UserNotifications/Center` is queued. `UserNotifications/Notification` is a name given here for the types
of a delivered notification, which the goal of `Center` leaves out; no item is queued for it.

Besides the rows of the report, entries exist for what those rows cannot be declared or used without:

- the two delegate methods the app implements, [respond] and [present];
- `UNNotificationSettings.authorizationStatus` and `UNUserNotificationCenter.requestAuthorization(options:)`,
  which the app reaches through protocols of its own;
- the types `UNNotificationRequest` and `UNNotificationContent`, whose members the app reads in a chain;
- of the enumeration and the two option sets, the documented conformances, `init(rawValue:)` and `rawValue`;
- `getNotificationSettings(completionHandler:)`, which shares its page with `notificationSettings()`.

What follows is the state this item left. [Center.md](Center.md) has since transcribed the types of its area whole.

Only `UNAuthorizationStatus` is transcribed whole. Every other type has `membersTranscribed` false, and
the owner's item transcribes the rest before its area is listed for the target. Left out so far:

- of the six classes' conformances, all: [center] and the others list those that come with `NSObject`,
  and every class but the center also has `NSCoding`, `NSSecureCoding` and `NSCopying`, with
  `init(coder:)`; `UNNotificationContent` has `NSMutableCopying` too;
- the other members of the classes, and `userNotificationCenter(_:openSettingsFor:)` of the delegate;
- the other static members of the option sets: `badge`, `carPlay`, `criticalAlert`,
  `providesAppNotificationSettings`, `provisional` and the deprecated `announcement` and `timeSensitive` of
  [options]; `badge` and the deprecated `alert` of [presentation];
- the completion form of [request-call] and the `async` forms of [respond] and [present].

## What the declarations say

- The classes among the ten types (`UNUserNotificationCenter`, `UNNotificationSettings`, `UNNotification`,
  `UNNotificationRequest`, `UNNotificationContent`, `UNNotificationResponse`) inherit directly from
  `NSObject`. Their entries give `class <Name>` as the pages do; the superclass stands in the relations of
  each page.
- `UNUserNotificationCenterDelegate` refines `NSObjectProtocol`, and both methods recorded are optional
  requirements [delegate-type] [respond] [present].
- `delegate` is weak, optional and settable [delegate].
- `notificationSettings()` and the `async` `requestAuthorization(options:)` have no page of their own: the
  addresses formed from their names answer 404. The page of the completion form prints each as its second
  declaration, and the entry carries that page's URL [settings-call] [request-call]. The first does not
  throw; the second throws and returns a `Bool`. `options` defaults to the empty set.
- The handler of `getNotificationSettings(completionHandler:)` and the handlers given to the two delegate
  methods are escaping and `@Sendable` [settings-call] [respond] [present].
- `UNNotificationResponse.notification`, `UNNotification.request` and `UNNotificationRequest.content` are
  read-only and marked `@NSCopying`; `userInfo` is a read-only `[AnyHashable : Any]` without that mark.
- The raw type of `UNAuthorizationStatus` is `Int`, that of both option sets `UInt`, from the page of each
  `init(rawValue:)`. `rawValue` has no page under these types; its entries name the requirement of
  `RawRepresentable` (https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property)
  with that type.

Availability is in each entry as its page gives it. On iOS the types begin with 10.0; `provisional` with
12.0; `ephemeral`, `banner` and `list` with 14.0. Where a page does not name a platform (tvOS for
`UNNotificationResponse`, its member, `userInfo` and [respond]; macOS, tvOS and watchOS for `ephemeral`),
the entry leaves it out. No entry is deprecated.

## Documented behavior, for the areas that will test it

- `current()` is the only way to get the center; an app does not create one [current].
- The delegate is to be set before the app finishes launching [delegate] [delegate-type].
- The status is `notDetermined` in an app that has never asked for authorization [status-prop].
- The system prompts at the first request only; the person's answer is stored, and later requests do not
  prompt [request-call]. The handlers of both calls may run on a background thread [settings-call]
  [request-call].
- [present] is called when a notification arrives while the app is in the foreground. Without the method
  nothing is presented; without any delegate the notification's own options apply.
- [respond] is called for the person's response to a notification. Both handlers must be called.
- For a remote notification `userInfo` is the whole payload [userInfo].

## Compile probes

Each only type-checks its reference, in closures that are never called, and records `compiles`. None may
call the center when the probe runs: `current()` and a request for authorization are behavior, and a
request would raise the system's prompt. The typed form is what confirms an entry, so a probe annotates
the parameter and the result, and does not let the compiler infer them.

Ten entries name a probe already on `main` with its golden: the eight `compile_ownership_type_` probes and
`compile_ownership_member_UNNotification_request` and `compile_ownership_member_UNNotificationResponse_notification`,
which are typed. The other ten witnesses on `main` infer the result type or join two entries; they stay,
named by no entry. Thirty-one probes are new:

| Probe | Reference |
|---|---|
| `compile_UNUserNotificationCenter_current` | `() -> UNUserNotificationCenter` |
| `compile_UNUserNotificationCenter_delegate` | read as `(any UNUserNotificationCenterDelegate)?`; assignment of a value of that type |
| `compile_UNUserNotificationCenter_getNotificationSettings` | call with a handler typed `@Sendable (UNNotificationSettings) -> Void` |
| `compile_UNUserNotificationCenter_notificationSettings` | `async` closure returning `UNNotificationSettings`, without `try` |
| `compile_UNUserNotificationCenter_requestAuthorization_options` | `async throws` closures returning `Bool`: one with a `UNAuthorizationOptions`, one without the argument |
| `compile_UNUserNotificationCenterDelegate_didReceive` | an `NSObject` subclass implementing the method as declared, and the optional method read from an `any UNUserNotificationCenterDelegate` |
| `compile_UNUserNotificationCenterDelegate_willPresent` | the same for the other method |
| `compile_UNNotificationSettings_authorizationStatus` | read as `UNAuthorizationStatus` |
| `compile_conformances_UNAuthorizationStatus` | a generic constraint for each of the six conformances |
| `compile_UNAuthorizationStatus_notDetermined`, `_denied`, `_authorized`, `_provisional`, `_ephemeral` | the case as a value and as a pattern of a `switch` |
| `compile_UNAuthorizationStatus_init_rawValue` | `(Int) -> UNAuthorizationStatus?` |
| `compile_UNAuthorizationStatus_rawValue` | `(UNAuthorizationStatus) -> Int` |
| `compile_conformances_UNAuthorizationOptions` | a generic constraint for each of the eight conformances |
| `compile_UNAuthorizationOptions_sound`, `_alert` | read as `UNAuthorizationOptions` |
| `compile_UNAuthorizationOptions_init_rawValue` | `(UInt) -> UNAuthorizationOptions` |
| `compile_UNAuthorizationOptions_rawValue` | `(UNAuthorizationOptions) -> UInt` |
| `compile_conformances_UNNotificationPresentationOptions` | a generic constraint for each of the eight conformances |
| `compile_UNNotificationPresentationOptions_banner`, `_list`, `_sound` | read as `UNNotificationPresentationOptions` |
| `compile_UNNotificationPresentationOptions_init_rawValue` | `(UInt) -> UNNotificationPresentationOptions` |
| `compile_UNNotificationPresentationOptions_rawValue` | `(UNNotificationPresentationOptions) -> UInt` |
| `compile_type_UNNotificationRequest`, `compile_type_UNNotificationContent` | the metatype |
| `compile_UNNotificationRequest_content` | read as `UNNotificationContent` |
| `compile_UNNotificationContent_userInfo` | read as `[AnyHashable : Any]` |

## Unspecified: confirm with a probe

- U1. The pinned SDK accepts the typed references: all 41 entry witnesses named above record
  `compiles: true` in their oracle goldens.
- U2. `rawValue` is accepted as `Int` for `UNAuthorizationStatus` and `UInt` for both option sets,
  as shown by `compile_UNAuthorizationStatus_rawValue`, `compile_UNAuthorizationOptions_rawValue`
  and `compile_UNNotificationPresentationOptions_rawValue`, each recording `compiles: true`.
- U3. Neither class satisfies `T: Sendable` in Swift 6. Oracle result
  `001797747050258-17412d5b` rejected the separate generic constraints with the error that
  each type does not conform to `Sendable`. The type declarations in `api-docs/UserNotifications.json`
  already omit that conformance. The repaired `compile_UNUserNotificationCenter_conforms_Sendable`
  and `compile_UNNotificationSettings_conforms_Sendable` use overloads with and without the
  generic constraint and record which overload the compiler selects for each class. Both
  oracle goldens record `conforms: false`.
- U4. Whether the compiler accepts delegate classes that omit `@Sendable` from their escaping
  completion handlers, as the first app does. `compile_delegate_plain_willPresent` and
  `compile_delegate_plain_didReceive` declare separate conforming classes with the app's handler
  types. Both oracle goldens record `compiles: true`.
  Acceptance alone cannot establish that an optional Objective-C
  requirement matches the method without diagnostics.

The Linux baseline run reported 0/51 PASS (51 FAIL), because the host lacks the UserNotifications
module. After the declarations were added and the inventory moved to the Nashi target,
`make conform FILTER=UserNotifications/FirstAppInventory` reported 51/51 PASS. After the
four follow-up probes and the isolation correction, it reported 55/55 PASS. See
[known gaps](../../known-gaps/UserNotifications/FirstAppInventory.md).

The Swift 6 call sites in `compile_UNUserNotificationCenter_notificationSettings` and
`compile_UNUserNotificationCenter_requestAuthorization_options` type-check on the oracle.
Together with U3, this constrains the declaration surface. The target uses
`nonisolated(nonsending)` on the two async methods to permit those calls without claiming
`Sendable` conformance for either class. This is a declaration choice and does not establish
the executor on which the system performs the operation.
The target's optional delegate requirement for presentation uses a trapping internal Objective-C
bridge for the Swift-defined option set. The notification delivery area must implement the
callback's representation and conversion before it delivers notifications.

The target re-exports Foundation so that the first app's `PushNotificationsHandler.swift`
can inherit from `NSObject` with only `import UserNotifications`. A target type-check of
that unmodified file in the app's Swift 5 language mode, alongside the app's
`DeepLink` and `DeepLinksHandler` declarations, completed without diagnostics.

The unmodified `Interactors/UserPermissionsInteractor.swift` also type-checked without
diagnostics using the Nashi target compiler in Swift 5 language mode. Its supporting context
contained the app's `AppState.permissions`, `Permissions` and `permissionKeyPath(for:)`
declarations, plus the `Store` alias and writable key-path subscript from `Utilities/Store.swift`,
with unrelated routing, system and SwiftUI declarations omitted. This checks the app's own
`SystemNotificationsCenter` and `SystemNotificationsSettings` conformances, including the ordinary
async throwing authorization requirement and the settings result returned as an existential.

## Compile observation limits

The ordinary oracle probe builder (`oracle/OracleHost/run.py`, `swiftc`) specifies
`-swift-version 6`. It returns compiler diagnostics for probes that fail to build, while a successful
build yields runtime records; the golden does not record compiler warnings. Consequently U4's
probes observe Swift 6 compile acceptance, and any compiler errors will come from the oracle's
build report. Comparing acceptance and diagnostics in Swift 5 and Swift 6, including warnings
on successful builds, requires a compiler-observation facility with selectable language modes
and diagnostics returned on success. The ordinary probe runner cannot perform that comparison.

## Not probed

- Swift 5 delegate acceptance and compiler diagnostics on successful builds (U4).
- The raw value of each case and option, and what `UNAuthorizationStatus(rawValue:)` gives for a value no
  case has (the app's unit tests pass 10). The pages give no numbers; reading `rawValue` of every case and
  option whole, and the initializer at -1, 0 to 5 and 10, would settle it.
- All behavior listed above. The values of a freshly installed app belong to `UserNotifications/Center`.
