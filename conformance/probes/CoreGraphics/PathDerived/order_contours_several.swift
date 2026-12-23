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

func probe_CoreGraphics_PathDerived_order_contours_several(_ r: Recorder) {
    let squares = [rect(0, 0, 50, 50), rect(100, 100, 50, 50), rect(200, 50, 50, 50)]
    for order in [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]] {
        let p = join(order.map { squares[$0] })
        r.record("squares_\(order[0])\(order[1])\(order[2])", list(p.normalized(using: .winding)))
    }
    let holes: [(String, CGPath, CGPath, CGPath)] = [
        ("level", rect(0, 0, 300, 100), rect(30, 30, 40, 40), rect(200, 30, 40, 40)),
        ("stacked", rect(0, 0, 100, 300), rect(30, 30, 40, 40), rect(30, 200, 40, 40))
    ]
    for (name, outline, first, second) in holes {
        r.record("\(name)_ab", list(join([outline, first, second]).normalized(using: .evenOdd)))
        r.record("\(name)_ba", list(join([outline, second, first]).normalized(using: .evenOdd)))
        r.record("\(name)_symmetricDifference", list(outline.symmetricDifference(join([first, second]), using: .winding)))
        r.record("\(name)_union", list(join([outline, first, second]).union(rect(400, 400, 20, 20), using: .evenOdd)))
    }
}
