// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private typealias C = (CGFloat, CGFloat)

private func poly(_ c: [C]) -> CGMutablePath {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: c[0].0, y: c[0].1))
    for q in c.dropFirst() { p.addLine(to: CGPoint(x: q.0, y: q.1)) }
    p.closeSubpath()
    return p
}

private func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGPath {
    CGPath(rect: CGRect(x: x, y: y, width: w, height: h), transform: nil)
}

private func join(_ paths: [CGPath]) -> CGPath {
    let p = CGMutablePath()
    for q in paths { p.addPath(q) }
    return p
}

// Each element as its type followed by its coordinates.
private func list(_ p: CGPath) -> [String: Any] {
    var elements: [[Double]] = []
    var subpaths = 0
    p.applyWithBlock { pointer in
        let element = pointer.pointee
        let type: Int
        let count: Int
        switch element.type {
        case .moveToPoint: type = 0; count = 1; subpaths += 1
        case .addLineToPoint: type = 1; count = 1
        case .addQuadCurveToPoint: type = 2; count = 2
        case .addCurveToPoint: type = 3; count = 3
        case .closeSubpath: type = 4; count = 0
        @unknown default: return
        }
        var entry = [Double(type)]
        for i in 0..<count {
            entry.append(Double(element.points[i].x))
            entry.append(Double(element.points[i].y))
        }
        elements.append(entry)
    }
    return ["subpaths": subpaths, "elements": elements]
}

func probe_CoreGraphics_PathDerived_order_start_concave_shapes(_ r: Recorder) {
    let u: [C] = [(0, 0), (100, 0), (100, 30), (30, 30), (30, 70), (100, 70), (100, 100), (0, 100)]
    let l: [C] = [(0, 0), (100, 0), (100, 40), (40, 40), (40, 100), (0, 100)]
    let longLow: [C] = [(0, 0), (100, 0), (100, 30), (30, 30), (30, 70), (70, 70), (70, 100), (0, 100)]
    let longHigh: [C] = [(0, 0), (70, 0), (70, 30), (30, 30), (30, 70), (100, 70), (100, 100), (0, 100)]
    let shapes: [(String, [C])] = [
        ("opensHighX", u),
        ("opensLowX", u.map { (100 - $0.0, $0.1) }),
        ("opensHighY", u.map { ($0.1, $0.0) }),
        ("opensLowY", u.map { ($0.1, 100 - $0.0) }),
        ("angle0", l),
        ("angle90", l.map { (100 - $0.1, $0.0) }),
        ("angle180", l.map { (100 - $0.0, 100 - $0.1) }),
        ("angle270", l.map { ($0.1, 100 - $0.0) }),
        ("combLongLowY", longLow),
        ("combLongHighY", longHigh)
    ]
    for (name, c) in shapes {
        r.record(name, list(poly(c).normalized(using: .winding)))
    }
}
