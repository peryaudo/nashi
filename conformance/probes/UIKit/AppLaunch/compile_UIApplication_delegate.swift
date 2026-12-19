// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplication_delegate(_ r: Recorder) {
    let _: (UIApplication) -> (any UIApplicationDelegate)? = { $0.delegate }
    let _: (UIApplication, (any UIApplicationDelegate)?) -> Void = { $0.delegate = $1 }
    r.record("compiled", true)
}
