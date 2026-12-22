// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_mismatched_ink_nib(_ r: Recorder) {
    let p = UIBezierPath(rect: CGRect(x: 3, y: 5, width: 80, height: 25))
    let q = UIBezierPath(rect: CGRect(x: 3, y: 5, width: 80, height: 25))
    r.record("before", p == q)
    q.lineWidth = 0.5
    r.record("after", [p == q, q == p])
}
