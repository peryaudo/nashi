// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_compile_UIApplication_deprecated(_ r: Recorder) {
    // Never called: the references are type-checked and no value without a golden is evaluated.
    let _: @MainActor () -> Void = {
        let _: (UIApplication) -> Void = { app in app.beginIgnoringInteractionEvents() }
        let _: (UIApplication) -> Void = { app in app.endIgnoringInteractionEvents() }
        let _: (UIApplication, TimeInterval) -> Void = { app, x0 in app.setMinimumBackgroundFetchInterval(x0) }
        let _: (UIApplication) -> Void = { app in app.cancelAllLocalNotifications() }
        let _: (UIApplication, TimeInterval, (() -> Void)?) -> Bool = { app, x0, x1 in app.setKeepAliveTimeout(x0, handler: x1) }
        let _: (UIApplication) -> Void = { app in app.clearKeepAliveTimeout() }
        let _: (UIApplication, URL) -> Bool = { app, x0 in app.openURL(x0) }
        let _: (UIApplication, UIImage?) -> Void = { app, x0 in app.setNewsstandIconImage(x0) }
        let _: NSNotification.Name = UIApplication.willChangeStatusBarFrameNotification
        let _: NSNotification.Name = UIApplication.didChangeStatusBarFrameNotification
        let _: NSNotification.Name = UIApplication.willChangeStatusBarOrientationNotification
        let _: NSNotification.Name = UIApplication.didChangeStatusBarOrientationNotification
        let _: String = UIApplication.statusBarFrameUserInfoKey
        let _: String = UIApplication.statusBarOrientationUserInfoKey
        let _: (UIApplication, Int) -> Int = { app, x0 in app.applicationIconBadgeNumber = x0; return app.applicationIconBadgeNumber }
        let _: (UIApplication, Bool) -> Bool = { app, x0 in app.isNetworkActivityIndicatorVisible = x0; return app.isNetworkActivityIndicatorVisible }
        let _: (UIApplication, Bool) -> Bool = { app, x0 in app.isStatusBarHidden = x0; return app.isStatusBarHidden }
        let _: (UIApplication) -> Bool = { app in app.isIgnoringInteractionEvents }
        let _: (UIApplication) -> UIWindow? = { app in app.keyWindow }
        let _: (UIApplication) -> CGRect = { app in app.statusBarFrame }
        let _: (UIApplication) -> TimeInterval = { app in app.statusBarOrientationAnimationDuration }
    }
    r.record("compiled", true)
}
