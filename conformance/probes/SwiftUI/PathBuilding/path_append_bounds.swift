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
func probe_SwiftUI_PathBuilding_path_append_bounds(_ r: Recorder) {
    let rect = CGRect(x: 8, y: 6, width: 100, height: 60)
    let ellipse = built { $0.addEllipse(in: rect) }
    let rounded = Path(roundedRect: rect, cornerSize: CGSize(width: 20, height: 10))
    for (name, other) in [("ellipse", ellipse), ("rounded", rounded)] {
        for (kind, transform) in [("identity", CGAffineTransform.identity), ("rotated", .init(rotationAngle: .pi / 4))] {
            var empty = Path()
            empty.addPath(other, transform: transform)
            r.record(name + kind + "Empty", values(empty))
            var filled = built { $0.move(to: point(0, 0)); $0.addLine(to: point(1, 1)) }
            filled.addPath(other, transform: transform)
            r.record(name + kind + "Filled", values(filled))
        }
    }
}
