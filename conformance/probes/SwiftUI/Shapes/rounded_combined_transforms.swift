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

@MainActor
func probe_SwiftUI_Shapes_rounded_combined_transforms(_ r: Recorder) {
    let rect = CGRect(x: 5, y: 7, width: 100, height: 60)
    let scale = CGAffineTransform(scaleX: 2, y: 0.5)
    let rotation = CGAffineTransform(rotationAngle: .pi / 6)
    let transforms = [scale.concatenating(rotation), rotation.concatenating(scale)]
    for (i, transform) in transforms.enumerated() {
        for (j, style) in [RoundedCornerStyle.circular, .continuous].enumerated() {
            var p = Path()
            p.addRoundedRect(in: rect, cornerSize: CGSize(width: 20, height: 10),
                             style: style, transform: transform)
            r.record("case\(i)_\(j)", values(p))
        }
    }
}
