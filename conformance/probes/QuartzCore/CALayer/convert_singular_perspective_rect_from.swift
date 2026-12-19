// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_singular_perspective_rect_from(_ r: Recorder) {
    let parent = CALayer(), child = CALayer(), sibling = CALayer()
    parent.bounds = CGRect(x: 0, y: 0, width: 500, height: 300)
    parent.anchorPoint = .zero
    child.bounds = CGRect(x: 0, y: 0, width: 100, height: 80)
    child.anchorPoint = .zero
    child.position = CGPoint(x: 130, y: 80)
    sibling.bounds = CGRect(x: 0, y: 0, width: 80, height: 60)
    sibling.anchorPoint = .zero
    sibling.position = CGPoint(x: 250, y: 130)
    sibling.transform = CATransform3DMakeScale(2, 0.5, 1)
    parent.addSublayer(child)
    parent.addSublayer(sibling)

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

    let singular = CATransform3DMakeScale(0, 2, 1)
    var perspective = CATransform3DIdentity
    perspective.m34 = -1.0 / 200
    let translated = CATransform3DConcat(singular, CATransform3DMakeTranslation(0, 0, 50))
    let tilted = CATransform3DConcat(singular, CATransform3DMakeRotation(.pi / 6, 1, 0, 0))
    let transforms = [singular, translated, tilted].map { CATransform3DConcat($0, perspective) }

    let inputs = [CGRect(x: 20, y: 15, width: 35, height: 20), CGRect(x: 80, y: 45, width: 20, height: 15)]
    for (transformIndex, transform) in transforms.enumerated() {
        child.transform = transform
        for (otherIndex, other) in [parent, sibling].enumerated() {
            for (inputIndex, input) in inputs.enumerated() {
                let outward = other.convert(input, from: child)
                let inward = child.convert(input, from: other)
                let key = String(transformIndex) + "-" + String(otherIndex) + "-" + String(inputIndex)
                record("outward-" + key, [outward.origin.x, outward.origin.y, outward.size.width, outward.size.height])
                record("inward-" + key, [inward.origin.x, inward.origin.y, inward.size.width, inward.size.height])
            }
        }
    }
}
