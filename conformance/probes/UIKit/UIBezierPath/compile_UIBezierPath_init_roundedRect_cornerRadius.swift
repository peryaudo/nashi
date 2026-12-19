// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_init_roundedRect_cornerRadius(_ r: Recorder) {
    let call: (CGRect, CGFloat) -> UIBezierPath = { a0, a1 in UIBezierPath(roundedRect: a0, cornerRadius: a1) }
    _ = call
    r.record("compiles", true)
}
