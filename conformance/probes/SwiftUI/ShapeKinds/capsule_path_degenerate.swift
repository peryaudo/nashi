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
func probe_SwiftUI_ShapeKinds_capsule_path_degenerate(_ r: Recorder) {
    r.record("continuous0", values(Capsule().path(in: CGRect(x: 105, y: 67, width: -100, height: -60))))
    r.record("continuous1", values(Capsule().path(in: CGRect(x: 5, y: 7, width: 0, height: 60))))
    r.record("continuous2", values(Capsule().path(in: CGRect(x: 5, y: 7, width: 100, height: 0))))
    r.record("continuous3", values(Capsule().path(in: CGRect(x: 5, y: 7, width: 0, height: 0))))
    r.record("circular0", values(Capsule(style: .circular).path(in: CGRect(x: 105, y: 67, width: -100, height: -60))))
    r.record("circular1", values(Capsule(style: .circular).path(in: CGRect(x: 5, y: 7, width: 0, height: 60))))
    r.record("circular2", values(Capsule(style: .circular).path(in: CGRect(x: 5, y: 7, width: 100, height: 0))))
    r.record("circular3", values(Capsule(style: .circular).path(in: CGRect(x: 5, y: 7, width: 0, height: 0))))
    r.record("nullContinuous", values(Capsule().path(in: CGRect.null)))
    r.record("nullCircular", values(Capsule(style: .circular).path(in: CGRect.null)))
}
