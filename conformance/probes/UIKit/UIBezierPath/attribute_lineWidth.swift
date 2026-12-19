// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_attribute_lineWidth(_ r: Recorder) {
    let p = UIBezierPath()
    p.lineWidth = 0
    r.record("value0", p.lineWidth)
    p.lineWidth = -3
    r.record("value1", p.lineWidth)
    p.lineWidth = 12
    r.record("value2", p.lineWidth)
}
