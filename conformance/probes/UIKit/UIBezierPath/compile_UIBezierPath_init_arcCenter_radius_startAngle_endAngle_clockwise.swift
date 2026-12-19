// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_init_arcCenter_radius_startAngle_endAngle_clockwise(_ r: Recorder) {
    let call: (CGPoint, CGFloat, CGFloat, CGFloat, Bool) -> UIBezierPath = { a0, a1, a2, a3, a4 in UIBezierPath(arcCenter: a0, radius: a1, startAngle: a2, endAngle: a3, clockwise: a4) }
    _ = call
    r.record("compiles", true)
}
