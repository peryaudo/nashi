// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_compile_UIRectCorner_topRight(_ r: Recorder) {
    let value: UIRectCorner = UIRectCorner.topRight
    _ = value
    r.record("compiles", true)
}
