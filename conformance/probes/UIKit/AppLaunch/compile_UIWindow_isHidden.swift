// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIWindow_isHidden(_ r: Recorder) {
    let _: (UIWindow) -> Bool = { $0.isHidden }
    let _: (UIWindow, Bool) -> Void = { $0.isHidden = $1 }
    r.record("compiled", true)
}
