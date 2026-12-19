<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UserNotifications/FirstAppInventory

The public compile witnesses have successful oracle goldens. The Linux target lacks this
module in the filtered probe build, so these 5 probes wait for
harness/first-app-modules and UserNotifications/FirstAppDeclarations.
They remain public, with their original goldens, and are not skipped. The report records
their Linux compile status independently of oracle ownership evidence.

Probe IDs below are relative to this area.

- `compile_ownership_member_current`
- `compile_ownership_member_getNotificationSettings`
- `compile_ownership_member_notificationSettings`
- `compile_ownership_member_requestAuthorization`
- `compile_ownership_type_UNUserNotificationCenter`
