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

func probe_CoreGraphics_PathDerived_order_shared_sliver_sides(_ r: Recorder) {
    let a = rect(0, 0, 100, 100)
    let shifted: [(String, CGPath)] = [
        ("lowX", rect(-1e-6, 0, 100, 100)),
        ("highY", rect(0, 1e-6, 100, 100)),
        ("lowY", rect(0, -1e-6, 100, 100))
    ]
    for (name, b) in shifted {
        r.record("\(name)_ab", list(a.union(b, using: .winding)))
        r.record("\(name)_ba", list(b.union(a, using: .winding)))
    }
}
