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
func probe_SwiftUI_PathBuilding_path_append_moves(_ r: Recorder) {
    let other = built { $0.move(to: point(40, 50)); $0.addLine(to: point(60, 55)) }
    var empty = built { $0.move(to: point(1, 2)); $0.addLine(to: point(30, 5)) }
    empty.addPath(Path())
    r.record("emptyAppended", values(empty))
    r.record("onEmpty", values(built { $0.addPath(other) }))
    var lone = built { $0.move(to: point(3, 9)) }
    lone.addPath(built { $0.move(to: point(70, 9)) })
    r.record("loneAfterMove", values(lone))
    var trailing = built { $0.move(to: point(1, 2)); $0.addLine(to: point(30, 5)); $0.move(to: point(80, 80)) }
    trailing.addPath(other)
    r.record("afterTrailingMove", values(trailing))
    var moveLast = built { $0.addPath(other) }
    moveLast.addPath(built { $0.move(to: point(70, 9)) })
    moveLast.addLine(to: point(75, 75))
    r.record("loneThenLine", values(moveLast))
}
