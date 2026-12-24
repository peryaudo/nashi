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
func probe_SwiftUI_ShapeKinds_stroked_style_dashed_path(_ r: Recorder) {
    let rect = CGRect(x: 5, y: 7, width: 100, height: 60)
    let path = Rectangle().stroke(style: StrokeStyle(lineWidth: 6, dash: [30, 20])).path(in: rect)
    r.record("path", values(path))
    let circle = Circle().inset(by: 4)
    let frame = CGRect(x: 0, y: 0, width: 80, height: 50)
    let dashed = StrokeStyle(lineWidth: 8, dash: [22, 1000])
    let shifted = StrokeStyle(lineWidth: 8, dash: [22, 1000], dashPhase: 1000)
    r.record("circle", values(circle.stroke(style: dashed).path(in: frame)))
    r.record("circleShifted", values(circle.stroke(style: shifted).path(in: frame)))
    for (name, side, length) in [("small", CGFloat(10), CGFloat(6)), ("large", CGFloat(400), CGFloat(250))] {
        let pattern = StrokeStyle(lineWidth: 2, dash: [length, 1000])
        r.record(name, values(Circle().stroke(style: pattern).path(in: CGRect(x: 0, y: 0, width: side, height: side))))
    }
    for length in [CGFloat(20), CGFloat(100)] {
        let pattern = StrokeStyle(lineWidth: 2, dash: [length, 1000])
        let capsule = Capsule(style: .continuous).stroke(style: pattern)
        r.record("capsule" + String(Int(length)), values(capsule.path(in: CGRect(x: 0, y: 0, width: 100, height: 60))))
    }
    let arch = Path("0 0 m 80 90 100 0 q") ?? Path()
    r.record("quadratic", values(arch.stroke(style: StrokeStyle(lineWidth: 2, dash: [70, 1000])).path(in: frame)))
    for (name, text, length) in [("smallQuadratic", "0 0 m 10 20 20 0 q", CGFloat(15)),
                                 ("largeQuadratic", "0 0 m 400 1000 800 0 q", CGFloat(600))] {
        let curve = Path(text) ?? Path()
        r.record(name, values(curve.stroke(style: StrokeStyle(lineWidth: 2, dash: [length, 1000])).path(in: frame)))
    }
}
