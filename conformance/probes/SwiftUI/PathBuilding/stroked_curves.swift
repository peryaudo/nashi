// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func coordinates(_ point: CGPoint) -> [Double] {
    [Double(point.x), Double(point.y)]
}

private func values(_ path: Path) -> [String: Any] {
    var elements: [[String: Any]] = []
    path.forEach { element in
        switch element {
        case .move(let point):
            elements.append(["kind": "move", "points": [coordinates(point)]])
        case .line(let point):
            elements.append(["kind": "line", "points": [coordinates(point)]])
        case .quadCurve(let point, let control):
            elements.append(["kind": "quad", "points": [coordinates(point), coordinates(control)]])
        case .curve(let point, let control1, let control2):
            elements.append(["kind": "curve", "points": [coordinates(point), coordinates(control1), coordinates(control2)]])
        case .closeSubpath:
            elements.append(["kind": "close"])
        @unknown default:
            elements.append(["kind": "unknown"])
        }
    }
    let bounds = path.boundingRect
    let box: [Double] = bounds.isNull ? [] : [
        Double(bounds.origin.x), Double(bounds.origin.y), Double(bounds.width), Double(bounds.height)
    ]
    return ["elements": elements, "bounds": box, "nullBounds": bounds.isNull,
            "current": path.currentPoint.map(coordinates) ?? [], "empty": path.isEmpty]
}

private func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

private func built(_ body: (inout Path) -> Void) -> Path {
    var path = Path()
    body(&path)
    return path
}

@MainActor
func probe_SwiftUI_PathBuilding_stroked_curves(_ r: Recorder) {
    let curve = built { $0.move(to: point(10, 50)); $0.addCurve(to: point(110, 50), control1: point(40, -40), control2: point(80, 140)) }
    r.record("curve", values(curve.strokedPath(StrokeStyle(lineWidth: 10, lineCap: .square))))
    let line = built { $0.move(to: point(10, 10)); $0.addLine(to: point(100, 10)) }
    r.record("dashed", values(line.strokedPath(StrokeStyle(lineWidth: 4, dash: [20, 10]))))
    r.record("zeroWidth", values(line.strokedPath(StrokeStyle(lineWidth: 0))))
    r.record("empty", values(Path().strokedPath(StrokeStyle(lineWidth: 5))))
    // one curve per record, from (0, 0) to (100, 0) or nearby
    let cubics: [(String, CGPoint, CGPoint, CGPoint)] = [
        ("gentle", point(100, 0), point(30, 20), point(70, 20)),
        ("sharp", point(40, 0), point(160, 90), point(-120, 90)),
        ("sShaped", point(100, 0), point(40, 70), point(60, -70)),
        ("nearlyStraight", point(100, 0), point(33, 1), point(66, 1))
    ]
    let quads: [(String, CGPoint, CGPoint)] = [
        ("gentle", point(100, 0), point(50, 30)),
        ("sharp", point(20, 0), point(120, 90)),
        ("sShaped", point(100, 60), point(100, 0)),
        ("nearlyStraight", point(100, 0), point(50, 1))
    ]
    for width in [CGFloat(1), 10, 40] {
        let style = StrokeStyle(lineWidth: width, lineCap: .butt)
        for (name, end, first, second) in cubics {
            let path = built { $0.move(to: point(0, 0)); $0.addCurve(to: end, control1: first, control2: second) }
            r.record("cubic_" + name + "_" + String(Int(width)), values(path.strokedPath(style)))
        }
        for (name, end, control) in quads {
            let path = built { $0.move(to: point(0, 0)); $0.addQuadCurve(to: end, control: control) }
            r.record("quad_" + name + "_" + String(Int(width)), values(path.strokedPath(style)))
        }
    }
    r.record("roundCapCubic", values(curve.strokedPath(StrokeStyle(lineWidth: 14, lineCap: .round, lineJoin: .round))))
    // the same single curves through CGPath, element by element
    func outline(_ path: CGPath, _ width: CGFloat) -> [[Any]] {
        var elements: [[Any]] = []
        path.copy(strokingWithWidth: width, lineCap: .butt, lineJoin: .miter, miterLimit: 10).applyWithBlock { pointer in
            let element = pointer.pointee
            let count: Int
            switch element.type {
            case .closeSubpath: count = 0
            case .addQuadCurveToPoint: count = 2
            case .addCurveToPoint: count = 3
            default: count = 1
            }
            elements.append([Int(element.type.rawValue), (0..<count).map { coordinates(element.points[$0]) }])
        }
        return elements
    }
    for width in [CGFloat(1), 10, 40] {
        for (name, end, first, second) in cubics {
            let path = CGMutablePath()
            path.move(to: point(0, 0))
            path.addCurve(to: end, control1: first, control2: second)
            r.record("cg_cubic_" + name + "_" + String(Int(width)), outline(path, width))
        }
        for (name, end, control) in quads {
            let path = CGMutablePath()
            path.move(to: point(0, 0))
            path.addQuadCurve(to: end, control: control)
            r.record("cg_quad_" + name + "_" + String(Int(width)), outline(path, width))
        }
    }
}
