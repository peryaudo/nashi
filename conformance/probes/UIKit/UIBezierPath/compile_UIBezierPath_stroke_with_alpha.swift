// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_stroke_with_alpha(_ r: Recorder) {
    let call: (UIBezierPath, CGBlendMode, CGFloat) -> Void = { value, a0, a1 in value.stroke(with: a0, alpha: a1) }
    _ = call
    r.record("compiles", true)
}
