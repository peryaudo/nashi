// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_currentPoint(_ r: Recorder) {
    let read: (UIBezierPath) -> CGPoint = { $0.currentPoint }
    _ = read
    r.record("compiles", true)
}
