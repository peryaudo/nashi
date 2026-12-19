// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_addCurve_to_controlPoint1_controlPoint2(_ r: Recorder) {
    let call: (UIBezierPath, CGPoint, CGPoint, CGPoint) -> Void = { value, a0, a1, a2 in value.addCurve(to: a0, controlPoint1: a1, controlPoint2: a2) }
    _ = call
    r.record("compiles", true)
}
