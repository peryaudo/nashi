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
func probe_SwiftUI_PathBuilding_arc_start(_ r: Recorder) {
    func arc(_ path: inout Path) {
        path.addArc(center: point(100, 60), radius: 30, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
    }
    func relative(_ path: inout Path) {
        path.addRelativeArc(center: point(100, 60), radius: 30, startAngle: .degrees(90), delta: .degrees(90))
    }
    let setups: [(String, (inout Path) -> Void)] = [
        ("empty", { _ in }),
        ("open", { $0.move(to: point(5, 5)); $0.addLine(to: point(20, 8)) }),
        ("closed", { $0.move(to: point(5, 5)); $0.addLine(to: point(20, 8)); $0.addLine(to: point(10, 30)); $0.closeSubpath() }),
        ("loneMove", { $0.move(to: point(3, 9)) })
    ]
    for (name, setup) in setups {
        var first = built(setup)
        arc(&first)
        r.record(name, values(first))
        var second = built(setup)
        relative(&second)
        r.record(name + "Relative", values(second))
    }
}
