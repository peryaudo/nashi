// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_equality_usesEvenOddFillRule(_ r: Recorder) {
    let p = UIBezierPath(rect: CGRect(x: 10, y: 20, width: 30, height: 40))
    let q = UIBezierPath(rect: CGRect(x: 10, y: 20, width: 30, height: 40))
    r.record("before", p == q)
    q.usesEvenOddFillRule = true
    r.record("after", [p == q, q == p])
}
