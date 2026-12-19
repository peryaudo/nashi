// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_bounds_negative(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 10, y: 20, width: -30, height: -40)
    r.record("bounds", [layer.bounds.origin.x, layer.bounds.origin.y, layer.bounds.size.width, layer.bounds.size.height].map { Double($0) })
    r.record("frame", [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
}
