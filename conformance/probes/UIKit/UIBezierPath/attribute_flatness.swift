// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_attribute_flatness(_ r: Recorder) {
    let p = UIBezierPath()
    p.flatness = 0
    r.record("value0", Double(p.flatness))
    p.flatness = -1
    r.record("value1", Double(p.flatness))
    p.flatness = 0.25
    r.record("value2", Double(p.flatness))
}
