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
func probe_SwiftUI_PathBuilding_curve_bounds(_ r: Recorder) {
    let alone = built {
        $0.move(to: point(10, 50))
        $0.addCurve(to: point(110, 50), control1: point(40, -40), control2: point(80, 140))
    }
    r.record("alone", values(alone))
    var after = built { $0.move(to: point(0, 100)); $0.addLine(to: point(10, 50)) }
    after.addCurve(to: point(110, 50), control1: point(-30, 90), control2: point(150, 20))
    r.record("after", values(after))
    // a shallow symmetric cubic of written control points, at three sizes and two places
    let shallow: [(String, CGPoint, CGPoint, CGPoint, CGPoint)] = [
        ("mid", point(72.12132, 42.12132), point(70.949747, 43.292893), point(69.050252, 43.292893), point(67.87868, 42.12132)),
        ("midFar", point(1002.12132, 502.12132), point(1000.949747, 503.292893), point(999.050252, 503.292893), point(997.87868, 502.12132)),
        ("small", point(70.5, 42.12132), point(70.223857, 42.397462), point(69.776143, 42.397462), point(69.5, 42.12132)),
        ("smallFar", point(1000.5, 502.12132), point(1000.223857, 502.397462), point(999.776143, 502.397462), point(999.5, 502.12132)),
        ("large", point(73, 42.12132), point(71.343146, 43.778174), point(68.656854, 43.778174), point(67, 42.12132)),
        ("largeFar", point(1003, 502.12132), point(1001.343146, 503.778174), point(998.656854, 503.778174), point(997, 502.12132))
    ]
    for (name, start, first, second, end) in shallow {
        r.record(name, values(built { $0.move(to: start); $0.addCurve(to: end, control1: first, control2: second) }))
    }
}
