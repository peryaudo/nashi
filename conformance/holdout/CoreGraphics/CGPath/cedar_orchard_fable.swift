// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_cedar_orchard_fable(_ r: Recorder) {
    let center = CGPoint(x: -19, y: 8)
    let start: CGFloat = .pi / 5
    let delta: CGFloat = .pi / 3
    let relative = CGMutablePath()
    relative.addRelativeArc(center: center, radius: 17, startAngle: start, delta: delta)
    let absolute = CGMutablePath()
    absolute.addArc(center: center, radius: 17, startAngle: start, endAngle: start + delta, clockwise: false)

    func coordinates(_ path: CGPath) -> [[String]] {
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
                entry.append(String(Double(point.x).bitPattern, radix: 16))
                entry.append(String(Double(point.y).bitPattern, radix: 16))
            }
            result.append(entry)
        }
        return result
    }

    r.record("relative", coordinates(relative))
    r.record("absolute", coordinates(absolute))
}
