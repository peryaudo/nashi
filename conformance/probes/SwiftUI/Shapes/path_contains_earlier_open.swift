// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_path_contains_earlier_open(_ r: Recorder) {
    var path = Path()
    path.move(to: CGPoint(x: 0, y: 0))
    path.addLine(to: CGPoint(x: 10, y: 0))
    path.addLine(to: CGPoint(x: 0, y: 10))
    path.move(to: CGPoint(x: 20, y: 20))
    path.addRect(CGRect(x: 20, y: 20, width: 10, height: 10))
    let points = [CGPoint(x: -3, y: 3), CGPoint(x: 3, y: 3), CGPoint(x: 13, y: 3), CGPoint(x: 25, y: 25)]
    r.record("winding", points.map { path.contains($0) })
    r.record("evenOdd", points.map { path.contains($0, eoFill: true) })
}
