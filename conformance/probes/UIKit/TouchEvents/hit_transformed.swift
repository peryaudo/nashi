// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_hit_transformed(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let child = UIView(frame: CGRect(x: 70, y: 70, width: 60, height: 20))
    root.addSubview(child)
    let p = CGPoint(x: 100, y: 105)
    r.record("original", root.hitTest(p, with: nil) === child)
    child.transform = CGAffineTransform(scaleX: 2, y: 3)
    r.record("scaled", root.hitTest(p, with: nil) === child)
    child.transform = CGAffineTransform(rotationAngle: .pi / 2)
    r.record("rotated", root.hitTest(p, with: nil) === child)
    r.record("rotatedOutside", root.hitTest(CGPoint(x: 125, y: 80), with: nil) === child)
}
