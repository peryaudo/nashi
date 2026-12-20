<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UserNotifications/FirstAppInventory

The public compile witnesses have successful oracle goldens. This area is currently judged
on the Linux host, where the filtered build reports `no such module 'UserNotifications'`.
The Linux run of this area reported 0/51 PASS (51 FAIL). All 51 probes wait for
`harness/first-app-modules` and `UserNotifications/FirstAppDeclarations`.
They remain public, with their original goldens, and are not skipped. The report records
their Linux compile status independently of oracle ownership evidence.

Probe IDs below are relative to this area. Each has Linux status FAIL (build_error).

- `compile_ownership_member_UNAuthorizationOptions_alert`
- `compile_ownership_member_UNAuthorizationOptions_sound`
- `compile_ownership_member_UNNotificationContent_userInfo`
- `compile_ownership_member_UNNotificationRequest_content`
- `compile_ownership_member_UNNotificationResponse_notification`
- `compile_ownership_member_UNNotification_request`
- `compile_ownership_member_UNUserNotificationCenter_delegate_set`
- `compile_ownership_member_UNUserNotificationCenter_delegate`
- `compile_ownership_member_current`
- `compile_ownership_member_getNotificationSettings`
- `compile_ownership_member_notificationSettings`
- `compile_ownership_member_requestAuthorization`
- `compile_ownership_type_UNAuthorizationOptions`
- `compile_ownership_type_UNAuthorizationStatus`
- `compile_ownership_type_UNNotificationPresentationOptions`
- `compile_ownership_type_UNNotificationResponse`
- `compile_ownership_type_UNNotificationSettings`
- `compile_ownership_type_UNNotification`
- `compile_ownership_type_UNUserNotificationCenterDelegate`
- `compile_ownership_type_UNUserNotificationCenter`
- `compile_UNAuthorizationOptions_alert`
- `compile_UNAuthorizationOptions_init_rawValue`
- `compile_UNAuthorizationOptions_rawValue`
- `compile_UNAuthorizationOptions_sound`
- `compile_UNAuthorizationStatus_authorized`
- `compile_UNAuthorizationStatus_denied`
- `compile_UNAuthorizationStatus_ephemeral`
- `compile_UNAuthorizationStatus_init_rawValue`
- `compile_UNAuthorizationStatus_notDetermined`
- `compile_UNAuthorizationStatus_provisional`
- `compile_UNAuthorizationStatus_rawValue`
- `compile_UNNotificationContent_userInfo`
- `compile_UNNotificationPresentationOptions_banner`
- `compile_UNNotificationPresentationOptions_init_rawValue`
- `compile_UNNotificationPresentationOptions_list`
- `compile_UNNotificationPresentationOptions_rawValue`
- `compile_UNNotificationPresentationOptions_sound`
- `compile_UNNotificationRequest_content`
- `compile_UNNotificationSettings_authorizationStatus`
- `compile_UNUserNotificationCenterDelegate_didReceive`
- `compile_UNUserNotificationCenterDelegate_willPresent`
- `compile_UNUserNotificationCenter_current`
- `compile_UNUserNotificationCenter_delegate`
- `compile_UNUserNotificationCenter_getNotificationSettings`
- `compile_UNUserNotificationCenter_notificationSettings`
- `compile_UNUserNotificationCenter_requestAuthorization_options`
- `compile_conformances_UNAuthorizationOptions`
- `compile_conformances_UNAuthorizationStatus`
- `compile_conformances_UNNotificationPresentationOptions`
- `compile_type_UNNotificationContent`
- `compile_type_UNNotificationRequest`
