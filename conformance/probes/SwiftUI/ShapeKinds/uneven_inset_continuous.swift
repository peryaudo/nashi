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
func probe_SwiftUI_ShapeKinds_uneven_inset_continuous(_ r: Recorder) {
    let shape = UnevenRoundedRectangle(topLeadingRadius: 4, bottomLeadingRadius: 12, bottomTrailingRadius: 20, topTrailingRadius: 0, style: .continuous)
    for (index, rect) in [CGRect(x: 5, y: 7, width: 100, height: 60), CGRect(x: -3, y: 2, width: 44, height: 90)].enumerated() {
        let name = "rect" + String(index)
        r.record(name + "Amount0", values(shape.inset(by: 6).path(in: rect)))
        r.record(name + "Amount1", values(shape.inset(by: -8).path(in: rect)))
        r.record(name + "Amount2", values(shape.inset(by: 16).path(in: rect)))
        r.record(name + "Twice", values(shape.inset(by: 4).inset(by: 3).path(in: rect)))
        r.record(name + "TwiceIsSum", shape.inset(by: 4).inset(by: 3).path(in: rect) == shape.inset(by: 7).path(in: rect))
    }
}
