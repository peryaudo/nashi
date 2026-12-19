// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIRectCorner_init_rawValue(_ r: Recorder) {
    let call: (UInt) -> UIRectCorner = { a0 in UIRectCorner(rawValue: a0) }
    _ = call
    r.record("compiles", true)
}
