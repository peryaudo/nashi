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
func probe_SwiftUI_PathBuilding_applying_elements(_ r: Recorder) {
    let sample = built {
        $0.move(to: point(10, 12)); $0.addLine(to: point(60, 14)); $0.addQuadCurve(to: point(70, 50), control: point(90, 20))
        $0.addCurve(to: point(20, 60), control1: point(60, 80), control2: point(40, 40)); $0.closeSubpath()
        $0.move(to: point(100, 100))
    }

    let transforms: [CGAffineTransform] = [
        .init(translationX: 13, y: -8), .init(scaleX: 2, y: 0.5), .init(rotationAngle: .pi / 6), .init(scaleX: -1, y: 1),
        .init(a: 2, b: 0.5, c: 0.75, d: 1, tx: -4, ty: 9), .init(a: 1, b: 0, c: -0.25, d: -1.5, tx: 0, ty: 100)
    ]
    for (index, transform) in transforms.enumerated() {
        r.record("case\(index)", values(sample.applying(transform)))
    }
    r.record("source", values(sample))
}
