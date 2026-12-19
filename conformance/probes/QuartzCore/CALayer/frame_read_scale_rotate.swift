// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_read_scale_rotate(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 80, height: 40)
    layer.position = CGPoint(x: 120, y: 90)
    layer.transform = CATransform3DConcat(CATransform3DMakeScale(2, 0.5, 1), CATransform3DMakeRotation(.pi / 6, 0, 0, 1))
    r.record("center", layer.frame)
    layer.anchorPoint = CGPoint(x: 0.25, y: 0.75)
    r.record("offset", layer.frame)
}
