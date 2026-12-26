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
func probe_SwiftUI_PathBuilding_ellipse_append(_ r: Recorder) {
    let rect = CGRect(x: 8, y: 6, width: 40, height: 24)
    let alone = built { $0.addEllipse(in: rect) }
    r.record("alone", values(alone))
    r.record("equalsInit", alone == Path(ellipseIn: rect))
    r.record("afterLine", values(built {
        $0.move(to: point(70, 70)); $0.addLine(to: point(90, 90)); $0.addEllipse(in: rect)
    }))
    r.record("afterMove", values(built { $0.move(to: point(70, 70)); $0.addEllipse(in: CGRect(x: -30, y: 5, width: 14, height: 50)) }))
}
