// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_addArc_withCenter_radius_startAngle_endAngle_clockwise(_ r: Recorder) {
    let call: (UIBezierPath, CGPoint, CGFloat, CGFloat, CGFloat, Bool) -> Void = { value, a0, a1, a2, a3, a4 in value.addArc(withCenter: a0, radius: a1, startAngle: a2, endAngle: a3, clockwise: a4) }
    _ = call
    r.record("compiles", true)
}
