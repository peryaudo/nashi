// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_compile_UIApplication_absent_types(_ r: Recorder) {
    if #available(iOS 17.0, *) {
        let _: (UIApplication, UISceneSessionActivationRequest, ((any Error) -> Void)?) -> Void = { app, x0, x1 in app.activateSceneSession(for: x0, errorHandler: x1) }
    }
    let _: (UIApplication, UISceneSession, UISceneDestructionRequestOptions?, ((any Error) -> Void)?) -> Void = { app, x0, x1, x2 in app.requestSceneSessionDestruction(x0, options: x1, errorHandler: x2) }
    let _: (UIApplication, UISceneSession?, NSUserActivity?, UIScene.ActivationRequestOptions?, ((any Error) -> Void)?) -> Void = { app, x0, x1, x2, x3 in app.requestSceneSessionActivation(x0, userActivity: x1, options: x2, errorHandler: x3) }
    let _: (UIApplication) -> UIBackgroundRefreshStatus = { app in app.backgroundRefreshStatus }
    let _: (any UIStateRestoring, String) -> Void = { UIApplication.registerObject(forStateRestoration: $0, restorationIdentifier: $1) }
    let _: (UIApplication, [UIApplicationShortcutItem]?) -> [UIApplicationShortcutItem]? = { app, x0 in app.shortcutItems = x0; return app.shortcutItems }
    let _: (UIApplication) -> UIUserInterfaceLayoutDirection = { app in app.userInterfaceLayoutDirection }
    let _: (UIApplication, UILocalNotification) -> Void = { app, x0 in app.scheduleLocalNotification(x0) }
    let _: (UIApplication, UILocalNotification) -> Void = { app, x0 in app.presentLocalNotificationNow(x0) }
    let _: (UIApplication, UILocalNotification) -> Void = { app, x0 in app.cancelLocalNotification(x0) }
    let _: (UIApplication, Bool, UIStatusBarAnimation) -> Void = { app, x0, x1 in app.setStatusBarHidden(x0, with: x1) }
    let _: (UIApplication, UIStatusBarStyle, Bool) -> Void = { app, x0, x1 in app.setStatusBarStyle(x0, animated: x1) }
    let _: (UIApplication, UIInterfaceOrientation, Bool) -> Void = { app, x0, x1 in app.setStatusBarOrientation(x0, animated: x1) }
    let _: (UIApplication, UIUserNotificationSettings) -> Void = { app, x0 in app.registerUserNotificationSettings(x0) }
    let _: (UIApplication, UIRemoteNotificationType) -> Void = { app, x0 in app.registerForRemoteNotifications(matching: x0) }
    let _: (UIApplication) -> UIRemoteNotificationType = { app in app.enabledRemoteNotificationTypes() }
    let _: (UIApplication, UIWindow?) -> UIInterfaceOrientationMask = { app, x0 in app.supportedInterfaceOrientations(for: x0) }
    let _: (UIApplication) -> UIUserNotificationSettings? = { app in app.currentUserNotificationSettings }
    let _: (UIApplication, [UILocalNotification]?) -> [UILocalNotification]? = { app, x0 in app.scheduledLocalNotifications = x0; return app.scheduledLocalNotifications }
    let _: (UIApplication, UIInterfaceOrientation) -> UIInterfaceOrientation = { app, x0 in app.statusBarOrientation = x0; return app.statusBarOrientation }
    let _: (UIApplication, UIStatusBarStyle) -> UIStatusBarStyle = { app, x0 in app.statusBarStyle = x0; return app.statusBarStyle }
    let _: any UIActivityItemsConfigurationProviding = UIApplication.shared
    let _: any UIPasteConfigurationSupporting = UIApplication.shared
    let _: any UIResponderStandardEditActions = UIApplication.shared
    let _: any UIUserActivityRestoring = UIApplication.shared
    r.record("compiled", true)
}
