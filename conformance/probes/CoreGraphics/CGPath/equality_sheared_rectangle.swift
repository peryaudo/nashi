// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_sheared_rectangle(_ r: Recorder) {
    let rect = CGRect(x: 10, y: 20, width: 30, height: 40)
    var shear = CGAffineTransform(a: 1, b: 0, c: 0.5, d: 1, tx: 0, ty: 0)
    let initialized = CGPath(rect: rect, transform: &shear)
    let mutable = CGMutablePath()
    mutable.addRect(rect, transform: shear)
    let original = CGPath(rect: rect, transform: nil)
    guard let copied = original.mutableCopy(using: &shear) else {
        r.record("copyExists", false)
        return
    }
    r.record("copyExists", true)

    let paths: [(String, CGPath)] = [("initializer", initialized), ("mutable", mutable), ("copy", copied)]
    for (key, path) in paths {
        // Read exact transformed coordinates so rounding in an independent transform
        // cannot make the hand-drawn path differ from the builder's element sequence.
        var types: [CGPathElementType] = []
        var points: [CGPoint] = []
        path.applyWithBlock { pointer in
            let element = pointer.pointee
            types.append(element.type)
            if element.type == .moveToPoint || element.type == .addLineToPoint {
                points.append(element.points[0])
            }
        }
        let rectangleElements = types == [.moveToPoint, .addLineToPoint, .addLineToPoint, .addLineToPoint, .closeSubpath]
        r.record(key + "RectangleElements", rectangleElements)
        guard rectangleElements else { continue }

        let hand = CGMutablePath()
        hand.move(to: points[0])
        hand.addLine(to: points[1])
        hand.addLine(to: points[2])
        hand.addLine(to: points[3])
        hand.closeSubpath()
        var output = CGRect(x: 1, y: 2, width: 3, height: 4)
        r.record(key + "Recognized", path.isRect(&output))
        r.record(key + "Output", [Double(output.origin.x), Double(output.origin.y), Double(output.size.width), Double(output.size.height)])
        r.record(key + "Points", points.map { [Double($0.x), Double($0.y)] })
        r.record(key + "EqualHand", path == hand)
        r.record(key + "HashAgrees", path == hand ? path.hashValue == hand.hashValue : true)
    }
}
