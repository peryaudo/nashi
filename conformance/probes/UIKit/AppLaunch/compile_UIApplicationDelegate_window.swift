// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchWindowDelegate: NSObject, UIApplicationDelegate {
    var window: UIWindow?
}

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplicationDelegate_window(_ r: Recorder) {
    let _: any UIApplicationDelegate = AppLaunchWindowDelegate()
    let _: (AppLaunchWindowDelegate) -> UIWindow? = { $0.window }
    let _: (AppLaunchWindowDelegate, UIWindow?) -> Void = { $0.window = $1 }
    r.record("compiled", true)
}
