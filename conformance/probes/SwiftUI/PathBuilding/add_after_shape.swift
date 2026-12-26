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
func probe_SwiftUI_PathBuilding_add_after_shape(_ r: Recorder) {
    let rect = CGRect(x: 8, y: 6, width: 40, height: 24)
    func start(_ ellipse: Bool) -> Path {
        built { if ellipse { $0.addEllipse(in: rect) } else { $0.addRect(rect) } }
    }
    for (name, ellipse) in [("rect", false), ("ellipse", true)] {
        var lines = start(ellipse)
        lines.addLines([point(70, 80), point(90, 82)])
        r.record(name + "Lines", values(lines))
        var curve = start(ellipse)
        curve.addCurve(to: point(70, 80), control1: point(20, 60), control2: point(60, 30))
        r.record(name + "Curve", values(curve))
        var arc = start(ellipse)
        arc.addArc(center: point(100, 100), radius: 10, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        r.record(name + "Arc", values(arc))
    }
}
