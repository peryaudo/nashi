// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_apply(_ r: Recorder) {
    let call: (UIBezierPath, CGAffineTransform) -> Void = { value, a0 in value.apply(a0) }
    _ = call
    r.record("compiles", true)
}
