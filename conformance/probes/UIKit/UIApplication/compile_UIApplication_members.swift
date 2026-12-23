// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_compile_UIApplication_members(_ r: Recorder) {
    // Never called: the references are type-checked and no value without a golden is evaluated.
    let _: @MainActor () -> Void = {
        let _: (UIApplication) -> Void = { app in app.registerForRemoteNotifications() }
        let _: (UIApplication) -> Void = { app in app.unregisterForRemoteNotifications() }
        let _: (UIApplication) -> Void = { app in app.extendStateRestoration() }
        let _: (UIApplication) -> Void = { app in app.completeStateRestoration() }
        let _: (UIApplication) -> Void = { app in app.ignoreSnapshotOnNextApplicationLaunch() }
        let _: (UIApplication) -> Void = { app in app.beginReceivingRemoteControlEvents() }
        let _: (UIApplication) -> Void = { app in app.endReceivingRemoteControlEvents() }
        let _: (UIApplication) -> Bool = { app in app.isRegisteredForRemoteNotifications }
        let _: (UIApplication) -> Bool = { app in app.supportsMultipleScenes }
        let _: (UIApplication) -> Set<UISceneSession> = { app in app.openSessions }
        let _: (UIApplication) -> Bool = { app in app.supportsAlternateIcons }
        let _: (UIApplication) -> String? = { app in app.alternateIconName }
        let _: (UIApplication, UISceneSession) -> Void = { app, x0 in app.requestSceneSessionRefresh(x0) }
        let _: (UIApplication, String?, (@Sendable ((any Error)?) -> Void)?) -> Void = { app, x0, x1 in app.setAlternateIconName(x0, completionHandler: x1) }
        let _: @MainActor (UIApplication, String?) async throws -> Void = { app, name in try await app.setAlternateIconName(name) }
        let _: String = UIApplication.stateRestorationBundleVersionKey
        let _: String = UIApplication.stateRestorationSystemVersionKey
        let _: String = UIApplication.stateRestorationTimestampKey
        let _: String = UIApplication.stateRestorationUserInterfaceIdiomKey
        let _: String = UIApplication.stateRestorationViewControllerStoryboardKey
    }
    r.record("compiled", true)
}
