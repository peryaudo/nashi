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

// Sample the original Bézier curves and measure distance to the nearest output chord.
// A fixed grid of 512 intervals per input curve gives a bounded lower estimate
// of the maximum error; it includes the midpoints of the observed subdivisions.
private func sampledDeviation(from original: CGPath, to flattened: CGPath) -> Double? {
    var chords: [(start: CGPoint, end: CGPoint)] = []
    var previous = CGPoint.zero
    var start = CGPoint.zero
    flattened.applyWithBlock { pointer in
        let element = pointer.pointee
        switch element.type {
        case .moveToPoint:
            previous = element.points[0]
            start = previous
        case .addLineToPoint, .closeSubpath:
            let end = element.type == .closeSubpath ? start : element.points[0]
            if chords.count <= 1024 { chords.append((previous, end)) }
            previous = end
        default: break
        }
    }
    guard !chords.isEmpty, chords.count <= 1024 else { return nil }
    // Store the projection coefficients once per chord.
    let segments = chords.map { chord in
        let x = Double(chord.start.x)
        let y = Double(chord.start.y)
        let dx = Double(chord.end.x) - x
        let dy = Double(chord.end.y) - y
        return (x: x, y: y, dx: dx, dy: dy, lengthSquared: dx * dx + dy * dy)
    }
    var maxSquared = 0.0
    func sample(_ x: Double, _ y: Double) {
        var nearest = Double.infinity
        for segment in segments {
            let offsetX = x - segment.x
            let offsetY = y - segment.y
            let projection = segment.lengthSquared == 0 ? 0 :
                (offsetX * segment.dx + offsetY * segment.dy) / segment.lengthSquared
            let t = min(1, max(0, projection))
            let ex = offsetX - t * segment.dx
            let ey = offsetY - t * segment.dy
            nearest = min(nearest, ex * ex + ey * ey)
        }
        maxSquared = max(maxSquared, nearest)
    }
    previous = .zero
    original.applyWithBlock { pointer in
        let element = pointer.pointee
        switch element.type {
        case .moveToPoint, .addLineToPoint:
            previous = element.points[0]
        case .addQuadCurveToPoint, .addCurveToPoint:
            let a = previous
            let b = element.points[0]
            let c = element.points[1]
            let isCubic = element.type == .addCurveToPoint
            let d = isCubic ? element.points[2] : c
            for i in 0...512 {
                let t = Double(i) / 512
                let u = 1 - t
                if isCubic {
                    let weights = (u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t)
                    let x = weights.0 * Double(a.x) + weights.1 * Double(b.x) + weights.2 * Double(c.x) + weights.3 * Double(d.x)
                    let y = weights.0 * Double(a.y) + weights.1 * Double(b.y) + weights.2 * Double(c.y) + weights.3 * Double(d.y)
                    sample(x, y)
                } else {
                    let weights = (u * u, 2 * u * t, t * t)
                    let x = weights.0 * Double(a.x) + weights.1 * Double(b.x) + weights.2 * Double(c.x)
                    let y = weights.0 * Double(a.y) + weights.1 * Double(b.y) + weights.2 * Double(c.y)
                    sample(x, y)
                }
            }
            previous = d
        default: break
        }
    }
    return maxSquared.squareRoot()
}

func probe_CoreGraphics_PathDerived_flatten_circle_hundredth(_ r: Recorder) {
    let p = circle()
    let result = p.flattened(threshold: 0.01)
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
    r.record("sampledBezierDeviation", sampledDeviation(from: p, to: result))
}
