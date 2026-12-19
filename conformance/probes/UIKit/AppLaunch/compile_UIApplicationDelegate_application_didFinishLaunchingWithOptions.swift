// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchDidFinishLaunchingWithOptionsDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool { true }
}

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplicationDelegate_application_didFinishLaunchingWithOptions(_ r: Recorder) {
    let _: any UIApplicationDelegate = AppLaunchDidFinishLaunchingWithOptionsDelegate()
    let _: (AppLaunchDidFinishLaunchingWithOptionsDelegate, UIApplication, [UIApplication.LaunchOptionsKey: Any]?) -> Bool = { $0.application($1, didFinishLaunchingWithOptions: $2) }
    r.record("compiled", true)
}
