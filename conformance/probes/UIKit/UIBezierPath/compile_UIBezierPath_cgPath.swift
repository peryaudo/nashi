// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_cgPath(_ r: Recorder) {
    let read: (UIBezierPath) -> CGPath = { $0.cgPath }
    _ = read
    let write: (UIBezierPath, CGPath) -> Void = { $0.cgPath = $1 }
    _ = write
    r.record("compiles", true)
}
