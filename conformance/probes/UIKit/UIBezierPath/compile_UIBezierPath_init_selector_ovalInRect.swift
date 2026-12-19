// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_init_selector_ovalInRect(_ r: Recorder) {
    let call: (CGRect) -> UIBezierPath = { a0 in UIBezierPath(ovalInRect: a0) }
    _ = call
    r.record("compiles", true)
}
