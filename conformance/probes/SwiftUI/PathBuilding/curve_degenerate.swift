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
func probe_SwiftUI_PathBuilding_curve_degenerate(_ r: Recorder) {
    r.record("cubicAtCurrent", values(built {
        $0.move(to: point(5, 6)); $0.addCurve(to: point(5, 6), control1: point(5, 6), control2: point(5, 6))
    }))
    r.record("quadAtCurrent", values(built { $0.move(to: point(15, 16)); $0.addQuadCurve(to: point(15, 16), control: point(15, 16)) }))
    r.record("twoMoves", values(built {
        $0.move(to: point(1, 1)); $0.move(to: point(20, 30)); $0.addCurve(to: point(60, 35), control1: point(30, 60), control2: point(50, 10))
    }))
    r.record("twoMovesQuad", values(built {
        $0.move(to: point(2, 3)); $0.move(to: point(22, 33)); $0.addQuadCurve(to: point(66, 36), control: point(40, 80))
    }))
}
