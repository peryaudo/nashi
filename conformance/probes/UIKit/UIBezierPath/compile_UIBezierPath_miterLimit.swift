// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_miterLimit(_ r: Recorder) {
    let read: (UIBezierPath) -> CGFloat = { $0.miterLimit }
    _ = read
    let write: (UIBezierPath, CGFloat) -> Void = { $0.miterLimit = $1 }
    _ = write
    r.record("compiles", true)
}
