// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_tangent_excess_1e12(_ r: Recorder) {
    let p = CGMutablePath()
    let turn = Double.pi / 2 + 1e-12
    p.move(to: CGPoint(x: 0, y: 0))
    p.addArc(tangent1End: CGPoint(x: 50, y: 0),
             tangent2End: CGPoint(x: 50 + 50 * cos(turn), y: 50 * sin(turn)), radius: 10)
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
