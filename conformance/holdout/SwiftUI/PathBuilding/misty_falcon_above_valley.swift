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
func probe_SwiftUI_PathBuilding_misty_falcon_above_valley(_ r: Recorder) {
    let oval = Path(ellipseIn: CGRect(x: 21, y: 13, width: 150, height: 58))
    r.record("arc", values(oval.trimmedPath(from: 0.15, to: 0.85)))
    let wave = built { $0.move(to: point(7, 9)); $0.addCurve(to: point(147, 29), control1: point(9, 12), control2: point(30, 180)) }
    r.record("wave", values(wave.trimmedPath(from: 0.4, to: 0.95)))
}
