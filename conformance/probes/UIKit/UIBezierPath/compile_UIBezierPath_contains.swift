// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_contains(_ r: Recorder) {
    let call: (UIBezierPath, CGPoint) -> Bool = { value, a0 in value.contains(a0) }
    _ = call
    r.record("compiles", true)
}
