// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_frame_projective_cross(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.bounds = CGRect(x: 0, y: 0, width: 1000, height: 800)
    parent.anchorPoint = .zero
    child.bounds = CGRect(x: 0, y: 0, width: 400, height: 80)
    child.anchorPoint = .zero
    parent.addSublayer(child)
    func record(_ key: String, _ components: [CGFloat]) {
        let classification = components.map { value -> String in
            if value.isNaN { return "nan" }
            if value == .infinity { return "positiveInfinity" }
            if value == -.infinity { return "negativeInfinity" }
            return "finite"
        }
        r.record(key + "-class", classification)
        r.record(key + "-values", components.map { $0.isFinite ? Double($0) : 0.0 })
    }
    var direct = CATransform3DIdentity
    direct.m14 = -1.0 / 200
    var perspective = CATransform3DIdentity
    perspective.m34 = -1.0 / 200
    let tilted = CATransform3DConcat(CATransform3DMakeRotation(-.pi / 3, 0, 1, 0), perspective)
    for (index, transform) in [direct, tilted].enumerated() {
        child.transform = transform
        for (widthIndex, width) in [CGFloat(199), 200, 400].enumerated() {
            child.bounds = CGRect(x: 0, y: 0, width: width, height: 80)
            let frame = child.frame
            let key = String(index) + "-" + String(widthIndex)
            record("frame-" + key, [frame.origin.x, frame.origin.y, frame.size.width, frame.size.height])
        }
    }
}
