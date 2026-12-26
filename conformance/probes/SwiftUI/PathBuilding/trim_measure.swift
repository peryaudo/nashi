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
func probe_SwiftUI_PathBuilding_trim_measure(_ r: Recorder) {
    let lines = built { $0.addLines([point(0, 0), point(10, 0), point(10, 90)]) }
    r.record("linesHalf", values(lines.trimmedPath(from: 0, to: 0.5)))
    r.record("linesMiddle", values(lines.trimmedPath(from: 0.05, to: 0.55)))
    let uneven = built { $0.move(to: point(0, 0)); $0.addCurve(to: point(100, 0), control1: point(5, 0), control2: point(10, 0)) }
    r.record("unevenHalf", values(uneven.trimmedPath(from: 0, to: 0.5)))
    let mixed = built {
        $0.move(to: point(0, 0)); $0.addCurve(to: point(100, 0), control1: point(0, 80), control2: point(100, 80)); $0.addLine(to: point(100, 200))
    }
    r.record("mixedHalf", values(mixed.trimmedPath(from: 0, to: 0.5)))
}
