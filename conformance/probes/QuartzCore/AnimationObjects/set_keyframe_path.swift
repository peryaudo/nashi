// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_set_keyframe_path(_ r: Recorder) {
    let path = CGMutablePath()
    path.move(to: CGPoint(x: 10, y: 20))
    path.addLine(to: CGPoint(x: 70, y: 50))
    let a = CAKeyframeAnimation(keyPath: "position")
    a.values = [1, 2]
    a.path = path
    r.record("box", a.path?.boundingBoxOfPath ?? .zero)
    r.record("sameInstance", (a.path as AnyObject?) === (path as AnyObject))
    path.addLine(to: CGPoint(x: 200, y: 5))
    r.record("boxAfterMutation", a.path?.boundingBoxOfPath ?? .zero)
    r.record("valuesCount", a.values?.count ?? -1)
    a.path = CGPath(rect: CGRect(x: 1, y: 2, width: 3, height: 4), transform: nil)
    let c = a.copy() as! CAKeyframeAnimation
    a.path = nil
    r.record("copiedBox", c.path?.boundingBoxOfPath ?? .zero)
    r.record("cleared", a.path == nil)
}
