// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_relative_quarter_following_line(_ r: Recorder) {
    let path = CGMutablePath()
    path.addRelativeArc(center: .zero, radius: 100, startAngle: 0, delta: .pi / 2 + 1e-8)

    var cubicEnds: [[Double]] = []
    path.applyWithBlock { pointer in
        let element = pointer.pointee
        if element.type == .addCurveToPoint {
            let end = element.points[2]
            cubicEnds.append([Double(end.x), Double(end.y)])
        }
    }
    r.record("cubicEnds", cubicEnds)
    r.record("arcCurrent", [Double(path.currentPoint.x), Double(path.currentPoint.y)])

    // At y = 50, a line from the listed cubic endpoint has x = 0.
    // A line from the reported current point has x near -5e-7.
    path.addLine(to: .zero)
    path.closeSubpath()
    let points = [
        CGPoint(x: -7.5e-7, y: 50),
        CGPoint(x: -2.5e-7, y: 50),
        CGPoint(x: 2.5e-7, y: 50),
    ]
    r.record("winding", points.map { path.contains($0, using: .winding) })
    r.record("evenOdd", points.map { path.contains($0, using: .evenOdd) })
    for (key, box) in [("controlBox", path.boundingBox), ("pathBox", path.boundingBoxOfPath)] {
        let values = [Double(box.origin.x), Double(box.origin.y), Double(box.size.width), Double(box.size.height)]
        r.record(key, values)
        r.record(key + "Bits", values.map { String($0.bitPattern, radix: 16) })
    }
}
