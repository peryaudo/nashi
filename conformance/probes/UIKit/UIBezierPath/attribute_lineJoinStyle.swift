// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_attribute_lineJoinStyle(_ r: Recorder) {
    let p = UIBezierPath()
    p.lineJoinStyle = .miter
    r.record("value0", p.lineJoinStyle.rawValue)
    p.lineJoinStyle = .round
    r.record("value1", p.lineJoinStyle.rawValue)
    p.lineJoinStyle = .bevel
    r.record("value2", p.lineJoinStyle.rawValue)
}
