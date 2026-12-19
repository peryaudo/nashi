// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_silk_ribbon(_ r: Recorder) {
    func elements(_ path: CGPath) -> [[Double]] {
        var result: [[Double]] = []
        path.applyWithBlock { pointer in
            let element = pointer.pointee
            let count: Int
            switch element.type {
            case .moveToPoint, .addLineToPoint: count = 1
            case .addQuadCurveToPoint: count = 2
            case .addCurveToPoint: count = 3
            case .closeSubpath: count = 0
            @unknown default: fatalError("Unknown path element")
            }
            var row = [Double(element.type.rawValue)]
            for i in 0..<count {
                row.append(Double(element.points[i].x))
                row.append(Double(element.points[i].y))
            }
            result.append(row)
        }
        return result
    }
    func state(_ p: UIBezierPath) -> [String: Any] {
        ["elements": elements(p.cgPath), "empty": p.isEmpty, "point": [Double(p.currentPoint.x), Double(p.currentPoint.y)],
         "bounds": [Double(p.bounds.origin.x), Double(p.bounds.origin.y), Double(p.bounds.size.width), Double(p.bounds.size.height)]]
    }
    let p = UIBezierPath()
    p.move(to: CGPoint(x: 9, y: 18))
    p.addQuadCurve(to: CGPoint(x: 60, y: 42), controlPoint: CGPoint(x: 23, y: 76))
    p.close()
    r.record("state", state(p))
}
