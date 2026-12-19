// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_init_rect(_ r: Recorder) {
    let call: (CGRect) -> UIBezierPath = { a0 in UIBezierPath(rect: a0) }
    _ = call
    r.record("compiles", true)
}
