// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_maple_leaf_drift(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 110, height: 70)
    layer.position = CGPoint(x: 120, y: 90)
    layer.transform = CATransform3DConcat(CATransform3DMakeScale(2, 0.5, 1), CATransform3DMakeRotation(.pi / 6, 0, 0, 1))
    layer.anchorPoint = CGPoint(x: 0.1, y: 0.6)
    r.record("f", [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
}
