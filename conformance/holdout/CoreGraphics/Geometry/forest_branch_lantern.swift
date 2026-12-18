// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_forest_branch_lantern(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    var value = CGPoint()
    value.x = CGFloat.infinity
    value.y = -CGFloat.infinity
    r.record("components", bits([value.x, value.y]))
}
