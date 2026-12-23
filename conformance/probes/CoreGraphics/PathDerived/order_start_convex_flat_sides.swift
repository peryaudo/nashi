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

// Every vertex first, in the given direction (f) and in the opposite one (b).
private func turns(_ c: [C]) -> [(String, CGPath)] {
    let n = c.count
    var result: [(String, CGPath)] = []
    for i in 0..<n {
        result.append(("f\(i)", poly((0..<n).map { c[(i + $0) % n] })))
        result.append(("b\(i)", poly((0..<n).map { c[(i + n - $0) % n] })))
    }
    return result
}

func probe_CoreGraphics_PathDerived_order_start_convex_flat_sides(_ r: Recorder) {
    let shapes: [(String, [C])] = [
        ("triangleLowY", [(0, 0), (100, 0), (30, 80)]),
        ("triangleHighY", [(0, 80), (100, 80), (70, 0)]),
        ("triangleLowX", [(0, 0), (80, 30), (0, 100)]),
        ("triangleHighX", [(80, 0), (80, 100), (0, 70)]),
        ("wide", [(0, 0), (100, 0), (100, 40), (0, 40)]),
        ("tall", [(0, 0), (40, 0), (40, 100), (0, 100)])
    ]
    for (name, c) in shapes {
        for (turn, p) in turns(c) {
            r.record("\(name)_\(turn)", list(p.normalized(using: .winding)))
        }
    }
    r.record("builtRect", list(rect(0, 0, 100, 40).normalized(using: .winding)))
}
