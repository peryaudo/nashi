// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_upward_turn_clockwise_moved(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 10, y: 20))
    p.addArc(center: CGPoint(x: -37, y: 32), radius: 4, startAngle: Double(-20) * .pi / 12,
             endAngle: Double(4) * .pi / 12, clockwise: true)
    var elements: [[String: Any]] = []
    p.applyWithBlock { pointer in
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
}
