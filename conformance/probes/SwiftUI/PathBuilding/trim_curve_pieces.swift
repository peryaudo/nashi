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
func probe_SwiftUI_PathBuilding_trim_curve_pieces(_ r: Recorder) {
    let quad = built { $0.move(to: point(10, 50)); $0.addQuadCurve(to: point(110, 50), control: point(60, -40)) }
    r.record("quad", values(quad.trimmedPath(from: 0.2, to: 0.8)))
    let cubic = built { $0.move(to: point(10, 50)); $0.addCurve(to: point(110, 50), control1: point(40, -40), control2: point(80, 140)) }
    r.record("cubic", values(cubic.trimmedPath(from: 0.2, to: 0.7)))
    let circle = Path(ellipseIn: CGRect(x: 0, y: 0, width: 100, height: 100))
    let other = built { $0.move(to: point(0, 0)); $0.addCurve(to: point(90, 90), control1: point(100, 10), control2: point(10, 120)) }
    r.record("otherCubic", values(other.trimmedPath(from: 0.35, to: 0.9)))
    r.record("eighth", values(circle.trimmedPath(from: 0, to: 0.125)))
    r.record("middle", values(circle.trimmedPath(from: 0.3, to: 0.6)))
    let joined = built {
        $0.move(to: point(0, 0)); $0.addLine(to: point(50, 0))
        $0.addQuadCurve(to: point(150, 0), control: point(100, 80)); $0.addLine(to: point(200, 0))
    }
    r.record("wholeQuadCutBefore", values(joined.trimmedPath(from: 0.1, to: 1)))
    r.record("wholeQuadCutAfter", values(joined.trimmedPath(from: 0, to: 0.9)))
}
