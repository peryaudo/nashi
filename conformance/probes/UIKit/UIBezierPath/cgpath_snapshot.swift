// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_cgpath_snapshot(_ r: Recorder) {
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
    let p = UIBezierPath()
    p.move(to: CGPoint(x: 10, y: 20))
    p.addLine(to: CGPoint(x: 40, y: 50))
    let old = p.cgPath
    r.record("before", elements(old))
    r.record("mutable", old is CGMutablePath)
    p.addLine(to: CGPoint(x: 80, y: 20))
    r.record("oldAfter", elements(old))
    r.record("new", elements(p.cgPath))
}
