// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_hit_alpha_ancestors(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let child = UIView(frame: root.bounds)
    root.addSubview(child)
    root.alpha = 0.05
    child.alpha = 0.05
    r.record("child", root.hitTest(CGPoint(x: 15, y: 15), with: nil) === child)
}
