// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_isEmpty(_ r: Recorder) {
    let read: (UIBezierPath) -> Bool = { $0.isEmpty }
    _ = read
    r.record("compiles", true)
}
