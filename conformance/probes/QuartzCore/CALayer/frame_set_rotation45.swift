// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_set_rotation45(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 80, height: 40)
    layer.position = CGPoint(x: 120, y: 90)
    layer.transform = CATransform3DMakeRotation(.pi / 4, 0, 0, 1)
    layer.frame = CGRect(x: 100, y: 130, width: 120, height: 70)
    r.record("bounds", layer.bounds)
    r.record("position", layer.position)
    r.record("frame", layer.frame)
    r.record("finite", [layer.bounds.width.isFinite, layer.bounds.height.isFinite, layer.position.x.isFinite, layer.position.y.isFinite])
}
