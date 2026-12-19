// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_init_cgPath(_ r: Recorder) {
    let call: (CGPath) -> UIBezierPath = { a0 in UIBezierPath(cgPath: a0) }
    _ = call
    r.record("compiles", true)
}
