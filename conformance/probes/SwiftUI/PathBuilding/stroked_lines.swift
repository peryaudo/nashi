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
func probe_SwiftUI_PathBuilding_stroked_lines(_ r: Recorder) {
    let polyline = built { $0.addLines([point(10, 12), point(90, 14), point(50, 70)]) }
    let square = Path(CGRect(x: 20, y: 20, width: 60, height: 40))
    let area = CGRect(x: 0, y: 0, width: 200, height: 100)
    for (name, path, style) in [("polyline", polyline, StrokeStyle(lineWidth: 8)),
                                ("square", square, StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round)),
                                ("bevel", polyline, StrokeStyle(lineWidth: 12, lineCap: .round, lineJoin: .bevel)),
                                ("bevelSquare", square, StrokeStyle(lineWidth: 10, lineJoin: .bevel))] {
        let stroked = path.strokedPath(style)
        r.record(name, values(stroked))
        r.record(name + "Equals", stroked == path.stroke(style: style).path(in: area))
    }
    let zigzag = built { $0.addLines([point(10, 80), point(30, 10), point(45, 75), point(120, 60), point(50, 55)]) }
    for width in [CGFloat(6), 20] {
        let style = StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
        r.record("zigzag" + String(Int(width)), values(zigzag.strokedPath(style)))
    }
    // the second segment is shorter than half the width times the tangent of half the turn, the first is not
    let short: [(String, [CGPoint])] = [
        ("shortLast", [point(0, 0), point(100, 0), point(90, 5)]),
        ("shortLastMirrored", [point(0, 0), point(100, 0), point(90, -5)]),
        ("shortFirst", [point(90, 5), point(100, 0), point(0, 0)])
    ]
    for (name, points) in short {
        let line = CGMutablePath()
        line.addLines(between: points)
        var elements: [[Any]] = []
        line.copy(strokingWithWidth: 20, lineCap: .butt, lineJoin: .miter, miterLimit: 10).applyWithBlock { pointer in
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
        r.record(name, elements)
        r.record(name + "Path", values(built { $0.addLines(points) }.strokedPath(StrokeStyle(lineWidth: 20))))
    }
}
