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
func probe_SwiftUI_PathBuilding_trim_closed_whole(_ r: Recorder) {
    let square = Path(CGRect(x: 0, y: 0, width: 40, height: 40))
    let whole = square.trimmedPath(from: 0, to: 1)
    r.record("whole", values(whole))
    r.record("equals", whole == square)
    r.record("half", values(square.trimmedPath(from: 0, to: 0.5)))
    r.record("late", values(square.trimmedPath(from: 0.6, to: 1)))
    r.record("nearly", values(square.trimmedPath(from: 0, to: 0.999)))
    let triangle = built { $0.addLines([point(0, 0), point(30, 0), point(30, 40)]); $0.closeSubpath() }
    r.record("triangle", values(triangle.trimmedPath(from: 0, to: 1)))
    r.record("triangleHalf", values(triangle.trimmedPath(from: 0.5, to: 1)))
    let followed = built {
        $0.addLines([point(0, 0), point(30, 0), point(30, 40)]); $0.closeSubpath()
        $0.move(to: point(100, 0)); $0.addLine(to: point(100, 80))
    }
    r.record("triangleThenPart", values(followed.trimmedPath(from: 0, to: 0.8)))
    r.record("triangleOnly", values(followed.trimmedPath(from: 0, to: 0.6)))
}
