// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_PathBuilding_compile_path_arcs(_ r: Recorder) {
    let reference = {
        var path = Path()
        path.addArc(center: .zero, radius: 1, startAngle: .zero, endAngle: .degrees(90), clockwise: true)
        path.addArc(center: .zero, radius: 1, startAngle: .zero, endAngle: .degrees(90), clockwise: false, transform: .identity)
        path.addArc(tangent1End: .zero, tangent2End: .zero, radius: 1)
        path.addArc(tangent1End: .zero, tangent2End: .zero, radius: 1, transform: .identity)
        path.addRelativeArc(center: .zero, radius: 1, startAngle: .zero, delta: .degrees(90))
        path.addRelativeArc(center: .zero, radius: 1, startAngle: .zero, delta: .degrees(90), transform: .identity)
    }
    _ = reference
    r.record("compiles", true)
}
