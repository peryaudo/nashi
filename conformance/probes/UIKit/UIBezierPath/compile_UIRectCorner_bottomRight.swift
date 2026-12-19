// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIRectCorner_bottomRight(_ r: Recorder) {
    let value: UIRectCorner = UIRectCorner.bottomRight
    _ = value
    r.record("compiles", true)
}
