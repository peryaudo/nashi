// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_bounds_position_unchanged(_ r: Recorder) {
    let layer = CALayer()
    layer.position = CGPoint(x: 100, y: 200)
    layer.bounds = CGRect(x: 5, y: 7, width: 20, height: 50)
    r.record("position", [Double(layer.position.x), Double(layer.position.y)])
}
