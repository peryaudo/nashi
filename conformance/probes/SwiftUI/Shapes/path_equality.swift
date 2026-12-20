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

@MainActor
func probe_SwiftUI_Shapes_path_equality(_ r: Recorder) {
    let rect = CGRect(x: 5, y: 7, width: 100, height: 60)
    var circular = Path()
    circular.addRoundedRect(in: rect, cornerSize: CGSize(width: 10, height: 10), style: .circular)
    var continuous = Path()
    continuous.addRoundedRect(in: rect, cornerSize: CGSize(width: 10, height: 10), style: .continuous)
    var zero = Path()
    zero.addRoundedRect(in: rect, cornerSize: .zero)
    r.record("equal", [circular == continuous, zero == Path(rect), circular == circular])
}
