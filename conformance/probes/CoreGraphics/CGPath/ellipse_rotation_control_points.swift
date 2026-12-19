// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_ellipse_rotation_control_points(_ r: Recorder) {
    let rect = CGRect(x: 10, y: 20, width: 30, height: 40)
    var transform = CGAffineTransform(rotationAngle: .pi / 6)
    let original = CGPath(ellipseIn: rect, transform: nil)
    let rotated = CGPath(ellipseIn: rect, transform: &transform)

    func coordinates(_ path: CGPath, applying transform: CGAffineTransform?) -> [[String]] {
        var result: [[String]] = []
        path.applyWithBlock { pointer in
            let element = pointer.pointee
            let count: Int
            switch element.type {
            case .moveToPoint, .addLineToPoint: count = 1
            case .addQuadCurveToPoint: count = 2
            case .addCurveToPoint: count = 3
            case .closeSubpath: count = 0
            @unknown default: count = 0
            }
            var entry = [String(element.type.rawValue)]
            for index in 0..<count {
                let point = element.points[index]
                let mapped = transform.map { point.applying($0) } ?? point
                entry.append(String(Double(mapped.x).bitPattern, radix: 16))
                entry.append(String(Double(mapped.y).bitPattern, radix: 16))
            }
            result.append(entry)
        }
        return result
    }

    r.record("mapped", coordinates(original, applying: transform))
    r.record("constructed", coordinates(rotated, applying: nil))
}
