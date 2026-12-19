// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_position_nan_boundary(_ r: Recorder) {
    let layer = CALayer()
    r.record("initial", [Double(layer.position.x), Double(layer.position.y)])
    layer.position = CGPoint(x: 0, y: 20)
    r.record("position", [Double(layer.position.x), Double(layer.position.y)])
}
