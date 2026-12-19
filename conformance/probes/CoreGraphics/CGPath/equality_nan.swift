// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_equality_nan(_ r: Recorder) {
    func makePath() -> CGMutablePath {
        let p = CGMutablePath()
        p.move(to: CGPoint(x: 1, y: 2))
        p.addCurve(to: CGPoint(x: 4, y: 5), control1: CGPoint(x: CGFloat.nan, y: 2), control2: CGPoint(x: 3, y: 4))
        return p
    }
    func elements(_ p: CGPath) -> [[String: Any]] {
        var result: [[String: Any]] = []
        p.applyWithBlock { pointer in
            let element = pointer.pointee
            let count: Int
            switch element.type {
            case .moveToPoint, .addLineToPoint: count = 1
            case .addQuadCurveToPoint: count = 2
            case .addCurveToPoint: count = 3
            case .closeSubpath: count = 0
            @unknown default: count = 0
            }
            let points = (0..<count).map { index in
                let point = element.points[index]
                return [Double(point.x), Double(point.y)]
            }
            result.append(["type": Int(element.type.rawValue), "points": points])
        }
        return result
    }
    let a = makePath()
    let b = makePath()
    r.record("aElements", elements(a))
    r.record("bElements", elements(b))
    r.record("equal", a == b)
    r.record("hashAgrees", a == b ? a.hashValue == b.hashValue : true)
    r.record("selfEqual", a == a)
}
