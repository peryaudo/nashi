// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_bounds_nan_boundary(_ r: Recorder) {
    let layer = CALayer()
    r.record("initial", [Double(layer.bounds.origin.x), Double(layer.bounds.origin.y), Double(layer.bounds.size.width), Double(layer.bounds.size.height)])
    layer.bounds = CGRect(x: 5, y: 6, width: 0, height: 40)
    r.record("zeroWidth", [Double(layer.bounds.origin.x), Double(layer.bounds.origin.y), Double(layer.bounds.size.width), Double(layer.bounds.size.height)])
}
