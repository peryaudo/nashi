// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_bounds(_ r: Recorder) {
    let read: (UIBezierPath) -> CGRect = { $0.bounds }
    _ = read
    r.record("compiles", true)
}
