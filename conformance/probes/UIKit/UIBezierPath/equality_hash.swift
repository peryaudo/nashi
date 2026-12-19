// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_equality_hash(_ r: Recorder) {
    let p = UIBezierPath(rect: CGRect(x: 10, y: 20, width: 30, height: 40))
    let q = UIBezierPath(rect: CGRect(x: 10, y: 20, width: 30, height: 40))
    let copy = p.copy() as! UIBezierPath
    r.record("equal", [p == q, p == copy, p == p])
    r.record("sameHash", [p.hash == q.hash, p.hash == copy.hash, p.hash == p.hash])
}
