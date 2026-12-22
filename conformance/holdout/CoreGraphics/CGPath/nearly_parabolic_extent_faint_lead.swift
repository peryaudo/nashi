// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func observe(_ p: CGPath, _ r: Recorder, bits: Bool = false) {
    var elements: [[String: Any]] = []
    p.applyWithBlock { pointer in
        let element = pointer.pointee
        let name: String
        let count: Int
        switch element.type {
        case .moveToPoint: name = "moveToPoint"; count = 1
        case .addLineToPoint: name = "addLineToPoint"; count = 1
        case .addQuadCurveToPoint: name = "addQuadCurveToPoint"; count = 2
        case .addCurveToPoint: name = "addCurveToPoint"; count = 3
        case .closeSubpath: name = "closeSubpath"; count = 0
        @unknown default: name = "unknown"; count = 0
        }
        var points: [[Double]] = []
        for i in 0..<count {
            let point = element.points[i]
            points.append([Double(point.x), Double(point.y)])
        }
        var entry: [String: Any] = ["type": name, "points": points]
        if bits {
            entry["bits"] = points.map { $0.map { String($0.bitPattern, radix: 16) } }
        }
        elements.append(entry)
    }
    r.record("elements", elements)
    r.record("empty", p.isEmpty)
    r.record("current", [Double(p.currentPoint.x), Double(p.currentPoint.y)])
    for (key, box) in [("controlBox", p.boundingBox), ("pathBox", p.boundingBoxOfPath)] {
        let values = [box.origin.x, box.origin.y, box.size.width, box.size.height].map { Double($0) }
        r.record(key, values)
        r.record(key + "Null", box.isNull)
        r.record(key + "Infinite", box.isInfinite)
        if bits {
            r.record(key + "Bits", values.map { String($0.bitPattern, radix: 16) })
        }
    }
}

func probe_CoreGraphics_CGPath_nearly_parabolic_extent_faint_lead(_ r: Recorder) {
    // The quadratic from 2 to 7 with control 500, written as a cubic, with the second
    // control moved up on x and down on y. The derivative's leading coefficient is then
    // about 1e-11 of its linear one.
    let start: CGFloat = 2
    let end: CGFloat = 7
    let quadraticControl: CGFloat = 500
    let offset: CGFloat = 221e-11
    let control1 = start + 2.0 / 3.0 * (quadraticControl - start)
    let control2 = end + 2.0 / 3.0 * (quadraticControl - end)
    let p = CGMutablePath()
    p.move(to: CGPoint(x: start, y: start))
    p.addCurve(to: CGPoint(x: end, y: end),
               control1: CGPoint(x: control1, y: control1),
               control2: CGPoint(x: control2 + offset, y: control2 - offset))
    observe(p, r, bits: true)
}
