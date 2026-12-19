// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_attribute_usesEvenOddFillRule(_ r: Recorder) {
    let p = UIBezierPath()
    p.usesEvenOddFillRule = true
    r.record("value0", p.usesEvenOddFillRule)
    p.usesEvenOddFillRule = false
    r.record("value1", p.usesEvenOddFillRule)
}
