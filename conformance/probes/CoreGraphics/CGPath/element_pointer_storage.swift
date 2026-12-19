// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_element_pointer_storage(_ r: Recorder) {
    var first = CGPoint(x: 3, y: 4)
    var second = CGPoint(x: 9, y: 10)
    withUnsafeMutablePointer(to: &first) { a in
        withUnsafeMutablePointer(to: &second) { b in
            var element = CGPathElement(type: .moveToPoint, points: a)
            r.record("initialPointer", element.points == a)
            r.record("initialPoint", [Double(element.points.pointee.x), Double(element.points.pointee.y)])
            element.type = .addLineToPoint
            element.points = b
            r.record("changedPointer", element.points == b)
            r.record("changedPoint", [Double(element.points.pointee.x), Double(element.points.pointee.y)])
            r.record("changedType", element.type.rawValue)
        }
    }
}
