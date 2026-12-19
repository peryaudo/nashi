// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_read_translation(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 80, height: 40)
    layer.position = CGPoint(x: 120, y: 90)
    layer.transform = CATransform3DMakeTranslation(30, -20, 0)
    r.record("center", layer.frame)
    layer.anchorPoint = CGPoint(x: 0.25, y: 0.75)
    r.record("offset", layer.frame)
}
