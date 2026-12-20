<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/FirstAppInventory

The public compile witnesses have successful oracle goldens. This area is currently judged
on the Linux host, where the filtered build reports missing modules CoreGraphics (75 probes) and
UIKit (26 probes). All 101 probes wait for the target CoreGraphics and UIKit modules and
UIKit/FirstAppDeclarations, UIKit/UIImageOnTarget and UIKit/SceneLifecycle.
The declaration witnesses also wait for their entries' owning areas in `api-docs/UIKit.json`,
including the keyboard notification, feedback generator and photo album declarations.
They remain public, with their original goldens, and are not skipped. The report records
their Linux compile status independently of oracle ownership evidence.

Probe IDs below are relative to this area.

The 72 declaration witnesses:

- `compile_UIApplication_OpenExternalURLOptionsKey_eventAttribution`
- `compile_UIApplication_OpenExternalURLOptionsKey_init_rawValue`
- `compile_UIApplication_OpenExternalURLOptionsKey_rawValue`
- `compile_UIApplication_OpenExternalURLOptionsKey_universalLinksOnly`
- `compile_UIApplication_keyboardWillHideNotification`
- `compile_UIApplication_keyboardWillShowNotification`
- `compile_UIApplication_openSettingsURLString`
- `compile_UIApplication_open_options_async`
- `compile_UIApplication_open_options_completionHandler`
- `compile_UIApplication_windows`
- `compile_UIBackgroundFetchResult_failed`
- `compile_UIBackgroundFetchResult_init_rawValue`
- `compile_UIBackgroundFetchResult_newData`
- `compile_UIBackgroundFetchResult_noData`
- `compile_UIBackgroundFetchResult_rawValue`
- `compile_UIFeedbackGenerator_init`
- `compile_UIImageWriteToSavedPhotosAlbum`
- `compile_UIImpactFeedbackGenerator_FeedbackStyle_heavy`
- `compile_UIImpactFeedbackGenerator_FeedbackStyle_init_rawValue`
- `compile_UIImpactFeedbackGenerator_FeedbackStyle_light`
- `compile_UIImpactFeedbackGenerator_FeedbackStyle_medium`
- `compile_UIImpactFeedbackGenerator_FeedbackStyle_rawValue`
- `compile_UIImpactFeedbackGenerator_FeedbackStyle_rigid`
- `compile_UIImpactFeedbackGenerator_FeedbackStyle_soft`
- `compile_UIImpactFeedbackGenerator_impactOccurred`
- `compile_UIImpactFeedbackGenerator_init_style`
- `compile_UINotificationFeedbackGenerator_FeedbackType_error`
- `compile_UINotificationFeedbackGenerator_FeedbackType_init_rawValue`
- `compile_UINotificationFeedbackGenerator_FeedbackType_rawValue`
- `compile_UINotificationFeedbackGenerator_FeedbackType_success`
- `compile_UINotificationFeedbackGenerator_FeedbackType_warning`
- `compile_UINotificationFeedbackGenerator_init`
- `compile_UINotificationFeedbackGenerator_notificationOccurred`
- `compile_UIOpenURLContext_url`
- `compile_UIResponder_keyboardFrameEndUserInfoKey`
- `compile_UIResponder_keyboardWillHideNotification`
- `compile_UIResponder_keyboardWillShowNotification`
- `compile_UISceneConfiguration_delegateClass`
- `compile_UISceneConfiguration_init_name_sessionRole`
- `compile_UISceneSession_Role_init_rawValue`
- `compile_UISceneSession_Role_rawValue`
- `compile_UISceneSession_Role_windowApplication`
- `compile_UISceneSession_role`
- `compile_UIWindow_Level_alert`
- `compile_UIWindow_Level_init`
- `compile_UIWindow_Level_init_rawValue`
- `compile_UIWindow_Level_normal`
- `compile_UIWindow_Level_rawValue`
- `compile_UIWindow_Level_statusBar`
- `compile_UIWindow_windowLevel`
- `compile_conformances_UIApplication_OpenExternalURLOptionsKey`
- `compile_conformances_UIBackgroundFetchResult`
- `compile_conformances_UIImpactFeedbackGenerator_FeedbackStyle`
- `compile_conformances_UINotificationFeedbackGenerator_FeedbackType`
- `compile_conformances_UISceneSession_Role`
- `compile_conformances_UIWindow_Level`
- `compile_type_UIApplication_OpenExternalURLOptionsKey`
- `compile_type_UIBackgroundFetchResult`
- `compile_type_UIFeedbackGenerator`
- `compile_type_UIImpactFeedbackGenerator`
- `compile_type_UIImpactFeedbackGenerator_FeedbackStyle`
- `compile_type_UINotificationFeedbackGenerator`
- `compile_type_UINotificationFeedbackGenerator_FeedbackType`
- `compile_type_UIOpenURLContext`
- `compile_type_UIScene`
- `compile_type_UISceneConfiguration`
- `compile_type_UISceneDelegate`
- `compile_type_UISceneSession`
- `compile_type_UISceneSession_Role`
- `compile_type_UIScene_ConnectionOptions`
- `compile_type_UIWindowSceneDelegate`
- `compile_type_UIWindow_Level`

The 29 ownership witnesses:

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
