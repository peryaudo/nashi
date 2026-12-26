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
func probe_SwiftUI_PathBuilding_derived_bounds(_ r: Recorder) {
    let circle = Path(ellipseIn: CGRect(x: 0, y: 0, width: 100, height: 100))
    r.record("rotatedCircle", values(circle.applying(CGAffineTransform(rotationAngle: .pi / 4))))
    let ellipse = Path(ellipseIn: CGRect(x: 8, y: 6, width: 40, height: 24))
    r.record("offsetEllipse", values(ellipse.offsetBy(dx: 30, dy: 40)))
    r.record("rotatedEllipse", values(ellipse.applying(CGAffineTransform(rotationAngle: .pi / 3))))
    let rounded = Path(roundedRect: CGRect(x: 8, y: 6, width: 100, height: 60), cornerSize: CGSize(width: 20, height: 10))
    r.record("offsetRounded", values(rounded.offsetBy(dx: -15, dy: 5)))
    r.record("rotatedRounded", values(rounded.applying(CGAffineTransform(rotationAngle: .pi / 4))))
    r.record("emptyApplied", values(Path().applying(CGAffineTransform(scaleX: 2, y: 3))))
    r.record("emptyOffset", values(Path().offsetBy(dx: 5, dy: 6)))
    let small = Path(ellipseIn: CGRect(x: 8, y: 6, width: 40, height: 24))
    r.record("flat", values(small.applying(CGAffineTransform(scaleX: 1, y: 0))))
    r.record("point", values(small.applying(CGAffineTransform(scaleX: 0, y: 0))))
    let circular = Path(roundedRect: CGRect(x: 8, y: 6, width: 100, height: 60), cornerSize: CGSize(width: 16, height: 16), style: .circular)
    r.record("circularScaled", values(circular.applying(CGAffineTransform(scaleX: 2, y: 0.5))))
}
