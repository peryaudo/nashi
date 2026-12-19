// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_bounds_child_resize(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    func pointValues(_ value: CGPoint) -> [Double] {
        [Double(value.x), Double(value.y)]
    }
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    let child = UIView(frame: CGRect(x: 9, y: 17, width: 30, height: 20))
    v.addSubview(child)
    v.bounds = CGRect(x: -10, y: 40, width: 150, height: 120)
    r.record("frame", rectValues(child.frame))
    r.record("center", pointValues(child.center))
}
