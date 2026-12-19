// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_projective_cross_rect_from(_ r: Recorder) {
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
        let inputs = [CGRect(x: -250, y: 15, width: 50, height: 20), CGRect(x: -250, y: 15, width: 100, height: 20), CGRect(x: 150, y: 15, width: 50, height: 20), CGRect(x: 150, y: 15, width: 150, height: 20), CGRect(x: 250, y: 15, width: 50, height: 20)]
        for (inputIndex, input) in inputs.enumerated() {
            let outward = parent.convert(input, from: child)
            let inward = child.convert(input, from: parent)
            let key = String(index) + "-" + String(inputIndex)
            record("outward-" + key, [outward.origin.x, outward.origin.y, outward.size.width, outward.size.height])
            record("inward-" + key, [inward.origin.x, inward.origin.y, inward.size.width, inward.size.height])
        }
    }
}
