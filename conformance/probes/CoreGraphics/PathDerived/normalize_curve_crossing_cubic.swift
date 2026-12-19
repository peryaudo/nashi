// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

private func cubic(_ first: CGPoint = CGPoint(x: 0, y: 100), _ second: CGPoint = CGPoint(x: 100, y: 100)) -> CGMutablePath {
    let p = CGMutablePath()
    p.move(to: .zero)
    p.addCurve(to: pt(100, 0), control1: first, control2: second)
    return p
}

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

func probe_CoreGraphics_PathDerived_normalize_curve_crossing_cubic(_ r: Recorder) {
    let p = cubic(pt(150, 100), pt(-50, 100))
    let result = p.normalized(using: .winding)
    r.record("path", describe(result, [pt(10, 50), pt(90, 50), pt(50, 50), pt(120, 50)], full: false))
    r.record("equalsInput", result == p)
    var recognized = CGRect.zero
    r.record("rectangle", result.isRect(&recognized))
}
