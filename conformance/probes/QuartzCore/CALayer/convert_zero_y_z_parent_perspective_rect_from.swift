// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_zero_y_z_parent_perspective_rect_from(_ r: Recorder) {
    let parent = CALayer(), child = CALayer(), sibling = CALayer()
    parent.bounds = CGRect(x: 0, y: 0, width: 500, height: 300)
    parent.anchorPoint = CGPoint(x: 0.5, y: 0.5)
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

    var perspective = CATransform3DIdentity
    perspective.m34 = -1.0 / 200
    let scales = [CATransform3DMakeScale(2, 0, 1), CATransform3DMakeScale(2, 3, 0)]
    let rotation = CATransform3DMakeRotation(.pi / 6, 1, 2, 3)
    let translation = CATransform3DMakeTranslation(0, 0, 50)
    let suffixes = [CATransform3DIdentity, rotation, translation, CATransform3DConcat(rotation, translation)]
    let inputs = [CGRect(x: 20, y: 15, width: 35, height: 20), CGRect(x: 130, y: 80, width: 30, height: 20)]

    for (scaleIndex, scale) in scales.enumerated() {
        for (suffixIndex, suffix) in suffixes.enumerated() {
            let transform = CATransform3DConcat(CATransform3DConcat(scale, suffix), perspective)
            parent.sublayerTransform = transform
            for (otherIndex, other) in [parent, sibling].enumerated() {
                for (inputIndex, input) in inputs.enumerated() {
                    let outward = other.convert(input, from: child)
                    let inward = child.convert(input, from: other)
                    let key = String(scaleIndex) + "-" + String(suffixIndex) + "-" + String(otherIndex) + "-" + String(inputIndex)
                    record("outward-" + key, [outward.origin.x, outward.origin.y, outward.size.width, outward.size.height])
                    record("inward-" + key, [inward.origin.x, inward.origin.y, inward.size.width, inward.size.height])
                }
            }
        }
    }
}
