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
func probe_SwiftUI_PathBuilding_arc_radius(_ r: Recorder) {
    for radius in [CGFloat(0), -25, 0.5] {
        let arc = built {
            $0.move(to: point(5, 5))
            $0.addArc(center: point(100, 60), radius: radius, startAngle: .degrees(0), endAngle: .degrees(135), clockwise: false)
        }
        r.record("arc\(Int(radius * 2))", values(arc))
        let relative = built {
            $0.addRelativeArc(center: point(70, 40), radius: radius, startAngle: .degrees(45), delta: .degrees(135))
        }
        r.record("relative\(Int(radius * 2))", values(relative))
    }
    for (place, center) in [("near", point(70, 40)), ("far", point(1000, 500))] {
        for radius in [CGFloat(0.25), 0.5, 1, 3] {
            r.record(place + String(Int(radius * 4)), values(built {
                $0.addRelativeArc(center: center, radius: radius, startAngle: .degrees(45), delta: .degrees(135))
            }))
        }
    }
}
