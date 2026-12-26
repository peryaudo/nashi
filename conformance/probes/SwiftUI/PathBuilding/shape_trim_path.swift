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
func probe_SwiftUI_PathBuilding_shape_trim_path(_ r: Recorder) {
    let rect = CGRect(x: 5, y: 7, width: 100, height: 60)
    r.record("rectangle", values(Rectangle().trim(from: 0.1, to: 0.6).path(in: rect)))
    r.record("rectangleEquals", Rectangle().trim(from: 0.1, to: 0.6).path(in: rect) == Rectangle().path(in: rect).trimmedPath(from: 0.1, to: 0.6))
    r.record("circle", values(Circle().trim(from: 0, to: 0.3).path(in: rect)))
    r.record("circleEquals", Circle().trim(from: 0, to: 0.3).path(in: rect) == Circle().path(in: rect).trimmedPath(from: 0, to: 0.3))
    r.record("ellipse", values(Ellipse().trim(from: 0.2, to: 0.7).path(in: rect)))
    r.record("tallEllipse", values(Ellipse().trim(from: 0, to: 0.9).path(in: CGRect(x: 30, y: 4, width: 40, height: 90))))
    r.record("defaults", values(Circle().trim().path(in: rect)))
    r.record("defaultsEqual", Rectangle().trim().path(in: rect) == Rectangle().path(in: rect))
    r.record("reversed", values(Rectangle().trim(from: 0.8, to: 0.2).path(in: rect)))
    r.record("outside", values(Rectangle().trim(from: -1, to: 2).path(in: rect)))
    let rounded = RoundedRectangle(cornerRadius: 16)
    let circular = RoundedRectangle(cornerRadius: 16, style: .circular)
    for (name, from, to) in [("early", CGFloat(0), CGFloat(0.3)), ("late", 0.4, 0.95)] {
        r.record("rounded_" + name, values(rounded.trim(from: from, to: to).path(in: rect)))
        r.record("circular_" + name, values(circular.trim(from: from, to: to).path(in: rect)))
        r.record("capsule_" + name, values(Capsule().trim(from: from, to: to).path(in: rect)))
    }
    r.record("roundedEquals", rounded.trim(from: 0.4, to: 0.95).path(in: rect) == rounded.path(in: rect).trimmedPath(from: 0.4, to: 0.95))
    r.record("capsuleEquals", Capsule().trim(from: 0.4, to: 0.95).path(in: rect) == Capsule().path(in: rect).trimmedPath(from: 0.4, to: 0.95))
}
