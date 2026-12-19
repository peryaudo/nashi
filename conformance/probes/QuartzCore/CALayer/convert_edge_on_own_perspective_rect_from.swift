// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_convert_edge_on_own_perspective_rect_from(_ r: Recorder) {
    let parent = CALayer(), child = CALayer()
    parent.bounds = CGRect(x: 0, y: 0, width: 300, height: 200)
    parent.anchorPoint = CGPoint(x: 0.5, y: 0.5)
    child.bounds = CGRect(x: 0, y: 0, width: 100, height: 80)
    child.anchorPoint = CGPoint(x: 0.5, y: 0.5)
    child.position = CGPoint(x: 150, y: 100)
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
    let angles = [CGFloat.pi / 2, -CGFloat.pi / 2]
    let rotations = angles.map { CATransform3DMakeRotation($0, 1, 0, 0) }
        + angles.map { CATransform3DMakeRotation($0, 0, 1, 0) }
    let offsets = [CGPoint.zero, CGPoint(x: 45, y: -35)]

    let inputs = [
        CGRect(x: 20, y: 15, width: 35, height: 30),
        CGRect(x: 150, y: 100, width: 30, height: 20),
        CGRect(x: 180, y: 50, width: 30, height: 30)
    ]
    for (rotationIndex, rotation) in rotations.enumerated() {
        for (offsetIndex, offset) in offsets.enumerated() {
            let translation = CATransform3DMakeTranslation(offset.x, offset.y, 0)
            let shiftedRotation = CATransform3DConcat(rotation, translation)
            child.transform = CATransform3DConcat(shiftedRotation, perspective)
            for (inputIndex, input) in inputs.enumerated() {
                let outward = parent.convert(input, from: child)
                let inward = child.convert(input, from: parent)
                let key = String(rotationIndex) + "-" + String(offsetIndex) + "-" + String(inputIndex)
                record("outward-" + key, [outward.origin.x, outward.origin.y, outward.size.width, outward.size.height])
                record("inward-" + key, [inward.origin.x, inward.origin.y, inward.size.width, inward.size.height])
            }
        }
    }
}
