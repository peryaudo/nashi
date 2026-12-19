// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_init_selector_CGPath(_ r: Recorder) {
    // The oracle compiler identifies this as the spelling available since Swift 3.
    let call: (CGPath) -> UIBezierPath = { a0 in UIBezierPath(cgPath: a0) }
    _ = call
    r.record("compiles", true)
}
