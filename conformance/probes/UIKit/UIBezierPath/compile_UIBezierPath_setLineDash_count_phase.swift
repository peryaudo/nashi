// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_setLineDash_count_phase(_ r: Recorder) {
    let call: (UIBezierPath, UnsafePointer<CGFloat>?, Int, CGFloat) -> Void = { value, a0, a1, a2 in value.setLineDash(a0, count: a1, phase: a2) }
    _ = call
    r.record("compiles", true)
}
