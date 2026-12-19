// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_center(_ r: Recorder) {
    let _: (UIView) -> CGPoint = { $0.center }
    let _: (UIView, CGPoint) -> Void = { $0.center = $1 }
    r.record("compiled", true)
}
