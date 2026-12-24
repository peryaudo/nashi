// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_marmot_below_glacier(_ r: Recorder) {
    let path = Path(ellipseIn: CGRect(x: -30, y: 6, width: 48, height: 130))
    let points: [CGPoint] = [CGPoint(x: -6, y: 71), CGPoint(x: -27, y: 12), CGPoint(x: 15, y: 130), CGPoint(x: -22, y: 26),
        CGPoint(x: -28, y: 71), CGPoint(x: 16, y: 71), CGPoint(x: -6, y: 8), CGPoint(x: -6, y: 137), CGPoint(x: 18, y: 71)]
    r.record("winding", points.map { path.contains($0) })
    r.record("evenOdd", points.map { path.contains($0, eoFill: true) })
    r.record("sameAsShape", path == Ellipse().path(in: CGRect(x: -30, y: 6, width: 48, height: 130)))
}
