// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private func nonisolatedReferences(_ app: UIApplication, _ name: String?, _ url: URL, _ handler: (@MainActor @Sendable () -> Void)?) {
    let first: UIBackgroundTaskIdentifier = app.beginBackgroundTask(withName: name, expirationHandler: handler)
    let _: UIBackgroundTaskIdentifier = app.beginBackgroundTask(withName: name)
    let _: UIBackgroundTaskIdentifier = app.beginBackgroundTask(expirationHandler: handler)
    let _: UIBackgroundTaskIdentifier = app.beginBackgroundTask()
    app.endBackgroundTask(first)
    let _: TimeInterval = app.backgroundTimeRemaining
    let _: Bool = app.isProtectedDataAvailable
    let _: Bool = app.canOpenURL(url)
}

@available(iOS 18.2, *)
private func nonisolatedDefaultReference(_ app: UIApplication, _ category: UIApplication.Category) throws -> Bool {
    try app.isDefault(category)
}

@MainActor
func probe_UIKit_UIApplication_compile_UIApplication_core(_ r: Recorder) {
    // Never called: the references are type-checked and no value without a golden is evaluated.
    let _: @MainActor () -> Void = {
        let _: NSNotification.Name = UIApplication.backgroundRefreshStatusDidChangeNotification
        let _: NSNotification.Name = UIApplication.protectedDataDidBecomeAvailableNotification
        let _: NSNotification.Name = UIApplication.protectedDataWillBecomeUnavailableNotification
        let _: NSNotification.Name = UIApplication.userDidTakeScreenshotNotification
        let _: NSNotification.Name = UIApplication.didEnterBackgroundNotification
        let _: NSNotification.Name = UIApplication.willEnterForegroundNotification
        let _: NSNotification.Name = UIApplication.willTerminateNotification
        let _: NSNotification.Name = UIApplication.didReceiveMemoryWarningNotification
        let _: NSNotification.Name = UIApplication.significantTimeChangeNotification
        let _: TimeInterval = UIApplication.backgroundFetchIntervalMinimum
        let _: TimeInterval = UIApplication.backgroundFetchIntervalNever
        let _: String = UIApplication.openNotificationSettingsURLString
        if #available(iOS 18.3, *) {
            let _: String = UIApplication.openDefaultApplicationsSettingsURLString
        }
        let _: NSExceptionName = UIApplication.invalidInterfaceOrientationException
        let _: (UIApplication, Bool) -> Bool = { app, x0 in app.isIdleTimerDisabled = x0; return app.isIdleTimerDisabled }
        let _: (UIApplication, Bool) -> Bool = { app, x0 in app.applicationSupportsShakeToEdit = x0; return app.applicationSupportsShakeToEdit }
        let _: (UIApplication) -> UIContentSizeCategory = { app in app.preferredContentSizeCategory }
        _ = nonisolatedReferences
        if #available(iOS 18.2, *) {
            _ = nonisolatedDefaultReference
        }
    }
    r.record("compiled", true)
}
