// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_rounded_square_size_200_ratio_32_5(_ r: Recorder) {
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
    let p = UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: 200, height: 200), cornerRadius: 65.0)
    r.record("state", state(p))
}
