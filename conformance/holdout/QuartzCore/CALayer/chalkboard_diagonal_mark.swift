// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_chalkboard_diagonal_mark(_ r: Recorder) {
    let layer = CALayer()
    layer.bounds = CGRect(x: 15, y: -25, width: 80, height: 40)
    layer.position = CGPoint(x: 120, y: 90)
    for (index, anchor) in [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 0.25, y: 0.75), CGPoint(x: -1, y: 2)].enumerated() {
        layer.anchorPoint = anchor
        layer.frame = CGRect(x: 100, y: 130, width: 150, height: 90)
        r.record("bounds-"+String(index), [Double(layer.bounds.origin.x), Double(layer.bounds.origin.y), Double(layer.bounds.size.width), Double(layer.bounds.size.height)])
        r.record("position-"+String(index), [Double(layer.position.x), Double(layer.position.y)])
        r.record("frame-"+String(index), [Double(layer.frame.origin.x), Double(layer.frame.origin.y), Double(layer.frame.size.width), Double(layer.frame.size.height)])
    }
}
