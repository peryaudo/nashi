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
func probe_SwiftUI_PathBuilding_trim_subpaths(_ r: Recorder) {
    let path = built {
        $0.move(to: point(0, 0)); $0.addLine(to: point(30, 0))
        $0.move(to: point(100, 50)); $0.addLine(to: point(100, 80))
        $0.move(to: point(200, 0)); $0.addLine(to: point(240, 0))
        $0.move(to: point(300, 300))
    }
    for (name, from, to) in [("half", CGFloat(0), CGFloat(0.5)), ("atEnd", 0, 0.3), ("across", 0.2, 0.8),
                             ("fromJoint", 0.6, 1), ("all", 0, 1)] {
        r.record(name, values(path.trimmedPath(from: from, to: to)))
    }
    let zero = built {
        $0.move(to: point(5, 5)); $0.addLine(to: point(5, 5)); $0.move(to: point(9, 9))
        $0.move(to: point(10, 10)); $0.addLine(to: point(20, 10))
    }
    r.record("zeroLength", values(zero.trimmedPath(from: 0, to: 1)))
    r.record("zeroLengthHalf", values(zero.trimmedPath(from: 0.5, to: 1)))
}
