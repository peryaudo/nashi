// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_uneven_stitch_rhythm(_ r: Recorder) {
    let p = UIBezierPath(rect: CGRect(x: 3, y: 5, width: 80, height: 25))
    let q = UIBezierPath(rect: CGRect(x: 3, y: 5, width: 80, height: 25))
    r.record("before", p == q)
    q.setLineDash([4, 1, 2], count: 3, phase: 2)
    r.record("after", [p == q, q == p])
}
