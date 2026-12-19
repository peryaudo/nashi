// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_lineCapStyle(_ r: Recorder) {
    let read: (UIBezierPath) -> CGLineCap = { $0.lineCapStyle }
    _ = read
    let write: (UIBezierPath, CGLineCap) -> Void = { $0.lineCapStyle = $1 }
    _ = write
    r.record("compiles", true)
}
