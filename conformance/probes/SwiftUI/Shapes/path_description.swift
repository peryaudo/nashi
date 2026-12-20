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
func probe_SwiftUI_Shapes_path_description(_ r: Recorder) {
    var rounded = Path()
    rounded.addRoundedRect(in: CGRect(x: 5, y: 7, width: 100, height: 60), cornerSize: CGSize(width: 10, height: 12))
    let paths = [Path(), Path(CGRect(x: 5, y: 7, width: 100, height: 60)),
        Path(CGRect(x: 1.0 / 3.0, y: 2.25, width: 10.125, height: 5.5)), rounded]
    for (i, p) in paths.enumerated() {
        let description = p.description
        r.record("text\(i)", description)
        if let parsed = Path(description) {
            r.record("parsed\(i)", values(parsed))
            r.record("equal\(i)", parsed == p)
        } else {
            r.record("parsed\(i)", nil)
        }
    }
}
