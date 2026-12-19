// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIWindow_rootViewController(_ r: Recorder) {
    let _: (UIWindow) -> UIViewController? = { $0.rootViewController }
    let _: (UIWindow, UIViewController?) -> Void = { $0.rootViewController = $1 }
    r.record("compiled", true)
}
