// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchActiveDelegate: NSObject, UIApplicationDelegate {
    func applicationDidBecomeActive(_ application: UIApplication) {}
}

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplicationDelegate_applicationDidBecomeActive(_ r: Recorder) {
    let _: any UIApplicationDelegate = AppLaunchActiveDelegate()
    let _: (AppLaunchActiveDelegate, UIApplication) -> Void = { $0.applicationDidBecomeActive($1) }
    r.record("compiled", true)
}
