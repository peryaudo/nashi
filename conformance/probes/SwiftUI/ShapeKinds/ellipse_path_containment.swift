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
}
