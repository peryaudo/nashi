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
func probe_SwiftUI_PathBuilding_arc_transformed(_ r: Recorder) {
    let transforms: [CGAffineTransform] = [
        .init(translationX: 13, y: -8), .init(scaleX: 2, y: 0.5), .init(rotationAngle: .pi / 6), .init(scaleX: -1, y: 1)
    ]
    for (index, transform) in transforms.enumerated() {
        let arc = built {
            $0.move(to: point(5, 5))
            $0.addArc(center: point(100, 60), radius: 30, startAngle: .degrees(0), endAngle: .degrees(90),
                      clockwise: false, transform: transform)
        }
        r.record("arc\(index)", values(arc))
        let relative = built {
            $0.addRelativeArc(center: point(40, 70), radius: 20, startAngle: .degrees(20), delta: .degrees(200), transform: transform)
        }
        r.record("relative\(index)", values(relative))
    }
}
