// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_size_infinity_boundary(_ r: Recorder) {
    let inputs = [
        CGRect(x: 10, y: 20, width: 40, height: -1_000_000),
        CGRect(x: 10, y: 20, width: 40, height: 1_000_000),
        CGRect(x: 10, y: 20, width: -1_000_000, height: 60),
        CGRect(x: 10, y: 20, width: 1_000_000, height: 60)
    ]
    for (index, input) in inputs.enumerated() {
        let layer = CALayer()
        layer.bounds = CGRect(x: 5, y: 6, width: 40, height: 60)
        layer.position = CGPoint(x: 100, y: 120)
        layer.anchorPoint = CGPoint(x: 0.25, y: 0.75)
        func recordGeometry(_ key: String) {
            let bounds = layer.bounds
            let position = layer.position
            let frame = layer.frame
            r.record(key + "-bounds", [Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.size.width), Double(bounds.size.height)])
            r.record(key + "-position", [Double(position.x), Double(position.y)])
            r.record(key + "-frame", [Double(frame.origin.x), Double(frame.origin.y), Double(frame.size.width), Double(frame.size.height)])
        }
        recordGeometry("before-" + String(index))
        layer.frame = input
        recordGeometry("after-" + String(index))
    }
}
