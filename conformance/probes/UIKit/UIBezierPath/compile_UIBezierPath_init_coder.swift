// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIBezierPath_init_coder(_ r: Recorder) {
    let call: (NSCoder) -> UIBezierPath? = { a0 in UIBezierPath(coder: a0) }
    _ = call
    r.record("compiles", true)
}
