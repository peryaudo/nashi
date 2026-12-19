// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_transform_position_unchanged(_ r: Recorder) {
    let layer = CALayer()
    layer.position = CGPoint(x: 100, y: 200)
    layer.transform = CATransform3DMakeScale(2, 3, 1)
    r.record("position", [Double(layer.position.x), Double(layer.position.y)])
}
