// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_edge_on_rect_from(_ r: Recorder) {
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
    child.position = CGPoint(x: 130, y: 80)
    let angle = CGFloat.pi / 2
    let angles = [angle - 0.000001, angle, angle + 0.000001]
    let transforms = angles.map { CATransform3DMakeRotation($0, 1, 0, 0) }
        + angles.map { CATransform3DMakeRotation($0, 0, 1, 0) }
    for (index, transform) in transforms.enumerated() {
        child.transform = transform
        let inputs = [CGRect(x: 20, y: 15, width: 35, height: 20), CGRect(x: 130, y: 80, width: 35, height: 20)]
        for (inputIndex, input) in inputs.enumerated() {
            let outward = parent.convert(input, from: child)
            let inward = child.convert(input, from: parent)
            let key = String(index) + "-" + String(inputIndex)
            record("outward-" + key, [outward.origin.x, outward.origin.y, outward.size.width, outward.size.height])
            record("inward-" + key, [inward.origin.x, inward.origin.y, inward.size.width, inward.size.height])
        }
    }
}
