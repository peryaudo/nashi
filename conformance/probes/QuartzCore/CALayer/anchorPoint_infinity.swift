// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_anchorPoint_infinity(_ r: Recorder) {
    let layer = CALayer()
    layer.anchorPoint = CGPoint(x: CGFloat.infinity, y: 0.5)
    r.record("stored", [Double(layer.anchorPoint.x), Double(layer.anchorPoint.y)])
}
