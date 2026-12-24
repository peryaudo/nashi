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
func probe_SwiftUI_ShapeKinds_bison_along_prairie(_ r: Recorder) {
    let rect = CGRect(x: -12, y: 8, width: 84, height: 126)
    r.record("outline", values(Rectangle().stroke(style: StrokeStyle(lineWidth: 16, lineJoin: .bevel)).path(in: rect)))
    let path = Ellipse().stroke(style: StrokeStyle(lineWidth: 16)).path(in: rect)
    r.record("bounds", box(path.boundingRect))
    let points: [CGPoint] = [CGPoint(x: 30, y: 71), CGPoint(x: -12, y: 71), CGPoint(x: -3, y: 71), CGPoint(x: 30, y: 8)]
    r.record("winding", points.map { path.contains($0) })
}
