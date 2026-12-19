// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_addLine_to(_ r: Recorder) {
    let call: (UIBezierPath, CGPoint) -> Void = { value, a0 in value.addLine(to: a0) }
    _ = call
    r.record("compiles", true)
}
