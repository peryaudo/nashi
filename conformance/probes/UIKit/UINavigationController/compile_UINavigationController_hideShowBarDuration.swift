// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_hideShowBarDuration(_ r: Recorder) {
    let _: () -> CGFloat = { UINavigationController.hideShowBarDuration }
    r.record("compiled", true)
}
