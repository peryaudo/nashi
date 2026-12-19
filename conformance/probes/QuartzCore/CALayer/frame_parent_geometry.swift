// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_parent_geometry(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 80, height: 40)
    layer.position = CGPoint(x: 120, y: 90)
    let parent = CALayer()
    parent.addSublayer(layer)
    parent.sublayerTransform = CATransform3DMakeScale(2, 2, 1)
    r.record("sublayerMap", layer.frame)
    parent.transform = CATransform3DMakeTranslation(40, 60, 0)
    r.record("parentMap", layer.frame)
    parent.bounds.origin = CGPoint(x: 30, y: 70)
    r.record("parentOrigin", layer.frame)
}
