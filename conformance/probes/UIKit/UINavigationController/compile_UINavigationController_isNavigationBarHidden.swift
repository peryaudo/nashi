// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_isNavigationBarHidden(_ r: Recorder) {
    let _: (UINavigationController) -> Bool = { $0.isNavigationBarHidden }
    let _: (UINavigationController, Bool) -> Void = { $0.isNavigationBarHidden = $1 }
    r.record("compiled", true)
}
