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
func probe_SwiftUI_PathBuilding_tangent_degenerate(_ r: Recorder) {
    r.record("atContact", values(built {
        $0.move(to: point(75, 20)); $0.addArc(tangent1End: point(100, 20), tangent2End: point(100, 90), radius: 25)
    }))
    r.record("collinear", values(built {
        $0.move(to: point(0, 0)); $0.addArc(tangent1End: point(30, 30), tangent2End: point(60, 60), radius: 15)
    }))
    r.record("reversing", values(built {
        $0.move(to: point(0, 0)); $0.addArc(tangent1End: point(80, 0), tangent2End: point(30, 0), radius: 15)
    }))
    r.record("zeroRadius", values(built {
        $0.move(to: point(10, 20)); $0.addArc(tangent1End: point(100, 20), tangent2End: point(100, 90), radius: 0)
    }))
    r.record("longRadius", values(built {
        $0.move(to: point(10, 20)); $0.addArc(tangent1End: point(30, 20), tangent2End: point(30, 40), radius: 90)
    }))
    r.record("afterClose", values(built {
        $0.addLines([point(10, 10), point(40, 10), point(40, 40)]); $0.closeSubpath()
        $0.addArc(tangent1End: point(100, 10), tangent2End: point(100, 80), radius: 20)
    }))
}
