// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func number(_ value: CGFloat) -> Any {
    let d = Double(value)
    if d.isFinite { return d }
    return String(d)
}

private func coordinates(_ point: CGPoint) -> [Any] {
    [number(point.x), number(point.y)]
}

private func box(_ rect: CGRect) -> [Any] {
    if rect.isNull { return [] }
    return [number(rect.origin.x), number(rect.origin.y), number(rect.size.width), number(rect.size.height)]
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
    let current: [Any] = path.currentPoint.map(coordinates) ?? []
    return ["elements": elements, "bounds": box(path.boundingRect), "current": current, "empty": path.isEmpty]
}

@MainActor
func probe_SwiftUI_ShapeKinds_stroked_style_circle_path(_ r: Recorder) {
    let rect = CGRect(x: 5, y: 7, width: 100, height: 60)
    let path = Circle().stroke(style: StrokeStyle(lineWidth: 10)).path(in: rect)
    let points: [CGPoint] = [CGPoint(x: 55, y: 37), CGPoint(x: 82, y: 37), CGPoint(x: 87, y: 37), CGPoint(x: 93, y: 37),
        CGPoint(x: 55, y: 4), CGPoint(x: 55, y: 10), CGPoint(x: 55, y: 20), CGPoint(x: 10, y: 37),
        CGPoint(x: 82, y: 38), CGPoint(x: 87, y: 38)]
    r.record("path", values(path))
    r.record("bounds", box(path.boundingRect))
    r.record("empty", path.isEmpty)
    r.record("winding", points.map { path.contains($0) })
    r.record("evenOdd", points.map { path.contains($0, eoFill: true) })
}
