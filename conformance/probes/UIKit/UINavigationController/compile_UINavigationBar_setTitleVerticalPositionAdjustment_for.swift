// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_setTitleVerticalPositionAdjustment_for(_ r: Recorder) {
    let _: (UINavigationBar, CGFloat, UIBarMetrics) -> Void = { $0.setTitleVerticalPositionAdjustment($1, for: $2) }
    r.record("compiled", true)
}
