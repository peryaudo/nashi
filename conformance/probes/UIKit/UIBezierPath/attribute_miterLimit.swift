// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_attribute_miterLimit(_ r: Recorder) {
    let p = UIBezierPath()
    p.miterLimit = 0
    r.record("value0", Double(p.miterLimit))
    p.miterLimit = -1
    r.record("value1", Double(p.miterLimit))
    p.miterLimit = 3
    r.record("value2", Double(p.miterLimit))
}
