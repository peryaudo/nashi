// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_stroke(_ r: Recorder) {
    let call: (UIBezierPath) -> Void = { value in value.stroke() }
    _ = call
    r.record("compiles", true)
}
