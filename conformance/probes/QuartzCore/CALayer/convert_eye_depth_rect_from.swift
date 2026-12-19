// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_eye_depth_rect_from(_ r: Recorder) {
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
    var perspective = CATransform3DIdentity
    perspective.m34 = -1.0 / 200
    parent.sublayerTransform = perspective
    for (index, depth) in [CGFloat(199), 200, 201, 250].enumerated() {
        child.zPosition = depth
        let inputs = [CGRect(x: 20, y: 15, width: 35, height: 20), CGRect(x: 0, y: 0, width: 40, height: 30)]
        for (inputIndex, input) in inputs.enumerated() {
            let outward = parent.convert(input, from: child)
            let inward = child.convert(input, from: parent)
            let key = String(index) + "-" + String(inputIndex)
            record("outward-" + key, [outward.origin.x, outward.origin.y, outward.size.width, outward.size.height])
            record("inward-" + key, [inward.origin.x, inward.origin.y, inward.size.width, inward.size.height])
        }
    }
}
