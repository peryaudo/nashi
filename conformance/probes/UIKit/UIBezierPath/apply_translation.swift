// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_apply_translation(_ r: Recorder) {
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
    p.move(to: CGPoint(x: 10, y: 20))
    p.addCurve(to: CGPoint(x: 40, y: 50), controlPoint1: CGPoint(x: -20, y: 80), controlPoint2: CGPoint(x: 90, y: -30))
    p.addQuadCurve(to: CGPoint(x: 80, y: 20), controlPoint: CGPoint(x: 60, y: 100))
    p.apply(CGAffineTransform(translationX: 5, y: -10))
    r.record("state", state(p))
}
