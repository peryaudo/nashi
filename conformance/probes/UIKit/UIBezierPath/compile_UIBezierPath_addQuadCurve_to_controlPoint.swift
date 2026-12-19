// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_addQuadCurve_to_controlPoint(_ r: Recorder) {
    let call: (UIBezierPath, CGPoint, CGPoint) -> Void = { value, a0, a1 in value.addQuadCurve(to: a0, controlPoint: a1) }
    _ = call
    r.record("compiles", true)
}
