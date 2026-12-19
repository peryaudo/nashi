// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_attribute_lineCapStyle(_ r: Recorder) {
    let p = UIBezierPath()
    p.lineCapStyle = .butt
    r.record("value0", p.lineCapStyle.rawValue)
    p.lineCapStyle = .round
    r.record("value1", p.lineCapStyle.rawValue)
    p.lineCapStyle = .square
    r.record("value2", p.lineCapStyle.rawValue)
}
