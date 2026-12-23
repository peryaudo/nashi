// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_QuartzCore_AnimationObjects_rowan_civet_drawn_route(_ r: Recorder) {
    let path = CGMutablePath()
    path.addEllipse(in: CGRect(x: 4, y: 6, width: 20, height: 40))
    let a = CAKeyframeAnimation()
    a.path = path
    r.record("box", a.path?.boundingBoxOfPath ?? .zero)
    let c = a.copy() as! CAKeyframeAnimation
    a.path = nil
    r.record("copied", c.path?.boundingBoxOfPath ?? .zero)
    r.record("cleared", a.path == nil)
}
