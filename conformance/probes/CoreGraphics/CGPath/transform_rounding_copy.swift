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

func probe_CoreGraphics_CGPath_transform_rounding_copy(_ r: Recorder) {
    let e: CGFloat = 1 + 0x1p-27
    let f: CGFloat = 1 + 0x1p-26
    var t = CGAffineTransform(a: e, b: 0, c: -f, d: 1, tx: 0, ty: 0)
    let q = CGMutablePath()
    q.move(to: CGPoint(x: e, y: 1))
    guard let p = q.mutableCopy(using: &t) else { r.record("copyExists", false); return }
    r.record("copyExists", true)
    observe(p, r, bits: true)
}
