// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_ellipse_path_containment(_ r: Recorder) {
    let path = Path(ellipseIn: CGRect(x: 10, y: 20, width: 100, height: 60))
    let points: [CGPoint] = [CGPoint(x: 60, y: 50), CGPoint(x: 13, y: 23), CGPoint(x: 107, y: 77),
        CGPoint(x: 24, y: 29), CGPoint(x: 27, y: 32), CGPoint(x: 12, y: 50), CGPoint(x: 108, y: 50),
        CGPoint(x: 60, y: 21), CGPoint(x: 60, y: 82), CGPoint(x: 10, y: 50), CGPoint(x: 110, y: 50),
        CGPoint(x: 60, y: 20), CGPoint(x: 60, y: 80)]
    r.record("winding", points.map { path.contains($0) })
    r.record("evenOdd", points.map { path.contains($0, eoFill: true) })
    let outline = Rectangle().stroke(style: StrokeStyle(lineWidth: 10))
        .path(in: CGRect(x: 5, y: 7, width: 100, height: 60))
    let level: [CGPoint] = [CGPoint(x: 2, y: 7), CGPoint(x: 8, y: 7), CGPoint(x: 55, y: 7), CGPoint(x: 108, y: 7),
        CGPoint(x: 2, y: 67), CGPoint(x: 55, y: 67), CGPoint(x: 2, y: 12), CGPoint(x: 55, y: 12),
        CGPoint(x: 2, y: 62), CGPoint(x: 2, y: 37), CGPoint(x: 55, y: 37)]
    r.record("strokedWinding", level.map { outline.contains($0) })
    r.record("strokedEvenOdd", level.map { outline.contains($0, eoFill: true) })
    var wedge = Path()
    wedge.move(to: CGPoint(x: 10, y: 10))
    wedge.addLine(to: CGPoint(x: 60, y: 40))
    wedge.addLine(to: CGPoint(x: 10, y: 70))
    wedge.closeSubpath()
    let beside: [CGPoint] = [CGPoint(x: 20, y: 40), CGPoint(x: 50, y: 40), CGPoint(x: 5, y: 40), CGPoint(x: 70, y: 40)]
    r.record("wedgeWinding", beside.map { wedge.contains($0) })
    r.record("wedgeEvenOdd", beside.map { wedge.contains($0, eoFill: true) })
}
