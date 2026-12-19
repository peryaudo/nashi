// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_position_bounds_unchanged(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 5, y: 7, width: 20, height: 50)
    layer.position = CGPoint(x: 100, y: 200)
    r.record("bounds", [Double(layer.bounds.origin.x), Double(layer.bounds.origin.y), Double(layer.bounds.size.width), Double(layer.bounds.size.height)])
}
