// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_nan_boundary(_ r: Recorder) {
    let layer = CALayer()
    r.record("initial", [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
    layer.frame = CGRect(x: 0, y: 20, width: 40, height: 50)
    r.record("frame", [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
    r.record("position", [Double(layer.position.x), Double(layer.position.y)])
}
