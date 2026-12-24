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
func probe_SwiftUI_ShapeKinds_infinite_input_paths(_ r: Recorder) {
    let bad = CGFloat.infinity
    let rects = [("origin", CGRect(x: bad, y: 7, width: 100, height: 60)),
                 ("size", CGRect(x: 5, y: 7, width: bad, height: 60))]
    for (name, rect) in rects {
        r.record(name + "Circle", values(Circle().path(in: rect)))
        r.record(name + "Ellipse", values(Ellipse().path(in: rect)))
        r.record(name + "Capsule", values(Capsule().path(in: rect)))
        r.record(name + "Uneven", values(UnevenRoundedRectangle(topLeadingRadius: 10).path(in: rect)))
        r.record(name + "PathEllipse", values(Path(ellipseIn: rect)))
    }
    let finite = CGRect(x: 5, y: 7, width: 100, height: 60)
    for (kind, style) in [("continuous", RoundedCornerStyle.continuous), ("circular", RoundedCornerStyle.circular)] {
        let shape = UnevenRoundedRectangle(topLeadingRadius: bad, bottomTrailingRadius: 10, style: style)
        r.record(kind + "Radius", values(shape.path(in: finite)))
    }
}
