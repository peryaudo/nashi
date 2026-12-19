// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_lineJoinStyle(_ r: Recorder) {
    let read: (UIBezierPath) -> CGLineJoin = { $0.lineJoinStyle }
    _ = read
    let write: (UIBezierPath, CGLineJoin) -> Void = { $0.lineJoinStyle = $1 }
    _ = write
    r.record("compiles", true)
}
