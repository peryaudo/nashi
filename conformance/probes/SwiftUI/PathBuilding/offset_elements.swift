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
func probe_SwiftUI_PathBuilding_offset_elements(_ r: Recorder) {
    let sample = built {
        $0.move(to: point(10, 12)); $0.addLine(to: point(60, 14)); $0.addQuadCurve(to: point(70, 50), control: point(90, 20))
        $0.addCurve(to: point(20, 60), control1: point(60, 80), control2: point(40, 40)); $0.closeSubpath()
        $0.move(to: point(100, 100))
    }

    r.record("first", values(sample.offsetBy(dx: 13, dy: -8)))
    r.record("second", values(sample.offsetBy(dx: -100.5, dy: 0.25)))
    r.record("zero", sample.offsetBy(dx: 0, dy: 0) == sample)
    let rect = CGRect(x: 5, y: 7, width: 100, height: 60)
    r.record("rectEquals", Path(rect).offsetBy(dx: 10, dy: 20) == Path(rect.offsetBy(dx: 10, dy: 20)))
    r.record("rect", values(Path(rect).offsetBy(dx: 10, dy: 20)))
    let moved = rect.offsetBy(dx: 10, dy: 20)
    let size = CGSize(width: 16, height: 16)
    let rounded = Path(roundedRect: rect, cornerSize: size, style: .continuous)
    r.record("continuousOffset", values(rounded.offsetBy(dx: 10, dy: 20)))
    r.record("continuousApplied", values(rounded.applying(CGAffineTransform(scaleX: 2, y: 0.5))))
    r.record("continuousEquals", rounded.offsetBy(dx: 10, dy: 20) == Path(roundedRect: moved, cornerSize: size, style: .continuous))
    r.record("continuousTranslatedEquals", rounded.applying(CGAffineTransform(translationX: 10, y: 20))
             == Path(roundedRect: moved, cornerSize: size, style: .continuous))
    r.record("capsuleEquals", Capsule().path(in: rect).offsetBy(dx: 10, dy: 20) == Capsule().path(in: moved))
}
