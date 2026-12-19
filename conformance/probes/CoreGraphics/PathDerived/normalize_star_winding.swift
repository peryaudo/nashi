// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func poly(_ points: [CGPoint], closed: Bool = false) -> CGMutablePath {
    let p = CGMutablePath()
    if let first = points.first {
        p.move(to: first)
        for point in points.dropFirst() { p.addLine(to: point) }
        if closed { p.closeSubpath() }
    }
    return p
}

private func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

private func star() -> CGMutablePath {
    let points = (0..<5).map { i -> CGPoint in
        let angle = Double(i) * 4 * Double.pi / 5
        return pt(CGFloat(100 * cos(angle)), CGFloat(100 * sin(angle)))
    }
    return poly(points, closed: true)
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

func probe_CoreGraphics_PathDerived_normalize_star_winding(_ r: Recorder) {
    let p = star()
    let result = p.normalized(using: .winding)
    r.record("path", describe(result, [.zero, pt(0, 30), pt(85, 0), pt(110, 0)], full: true))
    r.record("equalsInput", result == p)
    var recognized = CGRect.zero
    r.record("rectangle", result.isRect(&recognized))
}
