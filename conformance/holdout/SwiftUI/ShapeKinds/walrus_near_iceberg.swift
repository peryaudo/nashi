// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func number(_ value: CGFloat) -> Any {
    let d = Double(value)
    if d.isFinite { return d }
    return String(d)
}

private func coordinates(_ point: CGPoint) -> [Any] {
    [number(point.x), number(point.y)]
}

private func box(_ rect: CGRect) -> [Any] {
    if rect.isNull { return [] }
    return [number(rect.origin.x), number(rect.origin.y), number(rect.size.width), number(rect.size.height)]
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
    let current: [Any] = path.currentPoint.map(coordinates) ?? []
    return ["elements": elements, "bounds": box(path.boundingRect), "current": current, "empty": path.isEmpty]
}

@MainActor
func probe_SwiftUI_ShapeKinds_walrus_near_iceberg(_ r: Recorder) {
    r.record("r0", values(Path(ellipseIn: CGRect(x: -7, y: 19, width: 36, height: 148))))
    r.record("r1", values(Path(ellipseIn: CGRect(x: 2.5, y: 3.5, width: 17, height: 9))))
    r.record("r2", values(Path(ellipseIn: CGRect(x: 50, y: 40, width: -30, height: 24))))
    r.record("r3", values(Path(ellipseIn: CGRect(x: 9, y: 4, width: 0, height: 31))))
}
