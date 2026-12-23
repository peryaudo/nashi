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

// union and symmetricDifference in both operand orders, then both as subpaths of one path.
private func pair(_ r: Recorder, _ name: String, _ a: CGPath, _ b: CGPath) {
    for (order, x, y) in [("ab", a, b), ("ba", b, a)] {
        r.record("\(name)_\(order)_union", list(x.union(y, using: .winding)))
        r.record("\(name)_\(order)_symmetricDifference", list(x.symmetricDifference(y, using: .winding)))
        r.record("\(name)_\(order)_winding", list(join([x, y]).normalized(using: .winding)))
        r.record("\(name)_\(order)_evenOdd", list(join([x, y]).normalized(using: .evenOdd)))
    }
}

func probe_CoreGraphics_PathDerived_order_contours_two_apart(_ r: Recorder) {
    pair(r, "level", rect(0, 0, 50, 50), rect(100, 0, 50, 50))
    pair(r, "stacked", rect(0, 0, 50, 50), rect(0, 100, 50, 50))
    pair(r, "higherAtLowX", rect(0, 100, 50, 50), rect(100, 0, 50, 50))
    pair(r, "higherAtHighX", rect(0, 0, 50, 50), rect(100, 100, 50, 50))
    pair(r, "equalTopsTallAtLowX", rect(0, 0, 50, 100), rect(100, 50, 50, 50))
    pair(r, "equalTopsTallAtHighX", rect(0, 50, 50, 50), rect(100, 0, 50, 100))
}
