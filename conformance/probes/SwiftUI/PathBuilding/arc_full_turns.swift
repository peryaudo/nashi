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
func probe_SwiftUI_PathBuilding_arc_full_turns(_ r: Recorder) {
    for degrees in [360.0, -360.0, 450.0, -450.0, 810.0] {
        for clockwise in [false, true] {
            let path = built {
                $0.addArc(center: point(100, 60), radius: 30, startAngle: .degrees(0), endAngle: .degrees(degrees), clockwise: clockwise)
            }
            r.record("end\(Int(degrees))_" + (clockwise ? "cw" : "ccw"), values(path))
        }
    }
    for clockwise in [false, true] {
        let suffix = clockwise ? "cw" : "ccw"
        for (name, start, end) in [("twice", 0.0, 720.0), ("twiceBack", 0, -720), ("quarterOn", 90, 450), ("quarterBack", 90, -270)] {
            r.record(name + "_" + suffix, values(built {
                $0.addArc(center: point(100, 60), radius: 30, startAngle: .degrees(start), endAngle: .degrees(end), clockwise: clockwise)
            }))
        }
        r.record("afterLine_" + suffix, values(built {
            $0.move(to: point(5, 5)); $0.addLine(to: point(20, 8))
            $0.addArc(center: point(100, 60), radius: 30, startAngle: .degrees(0), endAngle: .degrees(360), clockwise: clockwise)
        }))
    }
    let setups: [(String, (inout Path) -> Void)] = [
        ("onMove", { $0.move(to: point(5, 5)) }),
        ("afterClose", { $0.addLines([point(5, 5), point(20, 8), point(10, 30)]); $0.closeSubpath() })
    ]
    for clockwise in [false, true] {
        let suffix = clockwise ? "cw" : "ccw"
        for (name, setup) in setups {
            var path = built(setup)
            path.addArc(center: point(100, 60), radius: 30, startAngle: .degrees(0), endAngle: .degrees(360), clockwise: clockwise)
            r.record(name + "_" + suffix, values(path))
        }
        for (name, start, end) in [("secondTurn", 360.0, 720.0), ("negativeTurn", -360, 0), ("toZero", 360, 0)] {
            r.record(name + "_" + suffix, values(built {
                $0.addArc(center: point(100, 60), radius: 30, startAngle: .degrees(start), endAngle: .degrees(end), clockwise: clockwise)
            }))
        }
    }
}
