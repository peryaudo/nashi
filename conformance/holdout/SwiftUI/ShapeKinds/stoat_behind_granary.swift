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
func probe_SwiftUI_ShapeKinds_stoat_behind_granary(_ r: Recorder) {
    let rect = CGRect(x: 17, y: -5, width: 74, height: 118)
    r.record("circle", values(Circle().inset(by: 11).path(in: rect)))
    r.record("ellipse", values(Ellipse().inset(by: -4.5).path(in: rect)))
    r.record("capsule", values(Capsule().inset(by: 2).inset(by: 5).path(in: rect)))
    r.record("uneven", values(UnevenRoundedRectangle(topLeadingRadius: 3, bottomLeadingRadius: 25, bottomTrailingRadius: 14,
                                                     topTrailingRadius: 9, style: .circular).inset(by: 7).path(in: rect)))
}
