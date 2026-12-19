// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_overlapping_rectangles_priority(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let back = UIView(frame: CGRect(x: 10, y: 10, width: 120, height: 120))
    let front = UIView(frame: CGRect(x: 40, y: 20, width: 120, height: 120))
    root.addSubview(back)
    root.addSubview(front)
    let p = CGPoint(x: 60, y: 60)
    r.record("front", root.hitTest(p, with: nil) === front)
    back.layer.zPosition = 50
    r.record("raised", root.hitTest(p, with: nil) === back)
    root.bringSubviewToFront(back)
    r.record("reordered", root.hitTest(p, with: nil) === back)
}
