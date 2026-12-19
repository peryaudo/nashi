// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_hit_shifted_bounds(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    root.bounds.origin = CGPoint(x: 50, y: 30)
    let child = UIView(frame: CGRect(x: 60, y: 40, width: 20, height: 20))
    root.addSubview(child)
    r.record("child", root.hitTest(CGPoint(x: 65, y: 45), with: nil) === child)
    r.record("outside", root.hitTest(CGPoint(x: 5, y: 5), with: nil) == nil)
    r.record("root", root.hitTest(CGPoint(x: 100, y: 70), with: nil) === root)
}
