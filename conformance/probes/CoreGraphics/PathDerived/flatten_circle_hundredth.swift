// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func circle(_ x: CGFloat = 0, _ y: CGFloat = 0, _ radius: CGFloat = 100) -> CGPath {
    CGPath(ellipseIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius), transform: nil)
}

private func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

private func describe(_ p: CGPath, _ points: [CGPoint] = [], full: Bool = true, bits: Bool = false) -> [String: Any] {
    var counts = [0, 0, 0, 0, 0]
    var elements: [[String: Any]] = []
    p.applyWithBlock { pointer in
        let element = pointer.pointee
        let index: Int
        let count: Int
        switch element.type {
        case .moveToPoint: index = 0; count = 1
        case .addLineToPoint: index = 1; count = 1
        case .addQuadCurveToPoint: index = 2; count = 2
        case .addCurveToPoint: index = 3; count = 3
        case .closeSubpath: index = 4; count = 0
        @unknown default: return
        }
        counts[index] += 1
        if full {
            let coordinates = (0..<count).map { i in
                [Double(element.points[i].x), Double(element.points[i].y)]
            }
            var entry: [String: Any] = ["type": index, "points": coordinates]
            if bits { entry["bits"] = coordinates.map { $0.map { String($0.bitPattern, radix: 16) } } }
            elements.append(entry)
        }
    }
    let box = p.boundingBoxOfPath
    let control = p.boundingBox
    var result: [String: Any] = [
        "empty": p.isEmpty, "null": box.isNull,
        "box": [box.origin.x, box.origin.y, box.width, box.height].map { Double($0) },
        "controlBox": [control.origin.x, control.origin.y, control.width, control.height].map { Double($0) },
        "counts": counts, "subpaths": counts[0],
        "winding": points.map { p.contains($0, using: .winding) },
        "evenOdd": points.map { p.contains($0, using: .evenOdd) }
    ]
    if full { result["elements"] = elements }
    return result
}

func probe_CoreGraphics_PathDerived_flatten_circle_hundredth(_ r: Recorder) {
    let result = circle().flattened(threshold: 0.01)
    r.record("path", describe(result, [.zero, pt(80, 0), pt(95, 0), pt(105, 0)], full: false))
    var previous = CGPoint.zero
    var start = CGPoint.zero
    var largest: CGFloat = 0
    result.applyWithBlock { pointer in
        let e = pointer.pointee
        if e.type == .moveToPoint { start = e.points[0]; previous = start }
        if e.type == .addLineToPoint || e.type == .closeSubpath {
            let end = e.type == .closeSubpath ? start : e.points[0]
            let x = (previous.x + end.x) / 2
            let y = (previous.y + end.y) / 2
            largest = max(largest, abs(100 - (x * x + y * y).squareRoot()))
            previous = end
        }
    }
    r.record("largestMidpointDeviation", Double(largest))
}
