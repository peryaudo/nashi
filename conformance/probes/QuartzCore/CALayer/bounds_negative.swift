// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_bounds_negative(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 10, y: 20, width: -30, height: -40)
    r.record("bounds", [layer.bounds.origin.x, layer.bounds.origin.y, layer.bounds.size.width, layer.bounds.size.height])
    r.record("frame", layer.frame)
}
