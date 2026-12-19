// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_usesEvenOddFillRule(_ r: Recorder) {
    let read: (UIBezierPath) -> Bool = { $0.usesEvenOddFillRule }
    _ = read
    let write: (UIBezierPath, Bool) -> Void = { $0.usesEvenOddFillRule = $1 }
    _ = write
    r.record("compiles", true)
}
