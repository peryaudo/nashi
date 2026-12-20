// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_titleVerticalPositionAdjustment_for(_ r: Recorder) {
    let _: (UINavigationBar, UIBarMetrics) -> CGFloat = { $0.titleVerticalPositionAdjustment(for: $1) }
    r.record("compiled", true)
}
