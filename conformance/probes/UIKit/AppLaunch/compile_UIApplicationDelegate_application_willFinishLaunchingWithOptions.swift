// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchWillFinishLaunchingWithOptionsDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool { true }
}

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplicationDelegate_application_willFinishLaunchingWithOptions(_ r: Recorder) {
    let _: any UIApplicationDelegate = AppLaunchWillFinishLaunchingWithOptionsDelegate()
    let _: (AppLaunchWillFinishLaunchingWithOptionsDelegate, UIApplication, [UIApplication.LaunchOptionsKey: Any]?) -> Bool = { $0.application($1, willFinishLaunchingWithOptions: $2) }
    r.record("compiled", true)
}
