// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_hidesBarsOnSwipe(_ r: Recorder) {
    let _: (UINavigationController) -> Bool = { $0.hidesBarsOnSwipe }
    let _: (UINavigationController, Bool) -> Void = { $0.hidesBarsOnSwipe = $1 }
    r.record("compiled", true)
}
