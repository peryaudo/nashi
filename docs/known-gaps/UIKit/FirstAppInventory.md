<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/FirstAppInventory

The public compile witnesses have successful oracle goldens. This area is currently judged
on the Linux host, where the filtered build reports `no such module 'UIKit'`. These 29 probes wait for
the target UIKit module and UIKit/FirstAppDeclarations, UIKit/UIImageOnTarget and UIKit/SceneLifecycle.
They remain public, with their original goldens, and are not skipped. The report records
their Linux compile status independently of oracle ownership evidence.

Probe IDs below are relative to this area.

- `compile_ownership_function_UIImageWriteToSavedPhotosAlbum`
- `compile_ownership_member_NSValue_cgRectValue`
- `compile_ownership_member_UIApplication_windows`
- `compile_ownership_member_UIImage_init_data`
- `compile_ownership_member_UIImpactFeedbackGenerator_FeedbackStyle_medium`
- `compile_ownership_member_UIImpactFeedbackGenerator_init`
- `compile_ownership_member_UIImpactFeedbackGenerator_init_medium`
- `compile_ownership_member_UINotificationFeedbackGenerator_FeedbackType_error`
- `compile_ownership_member_UINotificationFeedbackGenerator_FeedbackType_success`
- `compile_ownership_member_UINotificationFeedbackGenerator_init`
- `compile_ownership_member_UINotificationFeedbackGenerator_notificationOccurred_error`
- `compile_ownership_member_UINotificationFeedbackGenerator_notificationOccurred_success`
- `compile_ownership_member_UIOpenURLContext_url`
- `compile_ownership_member_UISceneConfiguration_init`
- `compile_ownership_member_UIWindow_Level_rawValue`
- `compile_ownership_member_UIWindow_drawHierarchy`
- `compile_ownership_member_UIWindow_frame`
- `compile_ownership_member_UIWindow_windowLevel`
- `compile_ownership_member_UIWindow_windowLevel_typed`
- `compile_ownership_type_UIBackgroundFetchResult`
- `compile_ownership_type_UIImage`
- `compile_ownership_type_UIImpactFeedbackGenerator`
- `compile_ownership_type_UINotificationFeedbackGenerator`
- `compile_ownership_type_UIOpenURLContext`
- `compile_ownership_type_UISceneConfiguration`
- `compile_ownership_type_UISceneSession`
- `compile_ownership_type_UIScene_ConnectionOptions`
- `compile_ownership_type_UIScene`
- `compile_ownership_type_UIWindowSceneDelegate`
