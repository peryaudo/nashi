// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_hidesBarsWhenVerticallyCompact(_ r: Recorder) {
    let _: (UINavigationController) -> Bool = { $0.hidesBarsWhenVerticallyCompact }
    let _: (UINavigationController, Bool) -> Void = { $0.hidesBarsWhenVerticallyCompact = $1 }
    r.record("compiled", true)
}
