// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_clockwise_turn_after_rectangle(_ r: Recorder) {
    let p = CGMutablePath()
    p.addRect(CGRect(x: 10, y: 20, width: 30, height: 40))
    p.addArc(center: .zero, radius: 100, startAngle: 0, endAngle: 2 * .pi, clockwise: true)
    let path: CGPath = p
    var elements: [[String: Any]] = []
    path.applyWithBlock { pointer in
        let element = pointer.pointee
        let count: Int
        switch element.type {
        case .moveToPoint, .addLineToPoint: count = 1
        case .addQuadCurveToPoint: count = 2
        case .addCurveToPoint: count = 3
        default: count = 0
        }
        let points = (0..<count).map { i in
            [element.points[i].x, element.points[i].y].map { (Double($0) * 1e6).rounded() / 1e6 }
        }
        elements.append(["type": Int(element.type.rawValue), "points": points])
    }
    r.record("elements", elements)
    r.record("current", [p.currentPoint.x, p.currentPoint.y].map { (Double($0) * 1e6).rounded() / 1e6 })
}
