// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_forest_branch_pebble(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    var value = CGSize()
    value.width = CGFloat.infinity
    value.height = -CGFloat.infinity
    r.record("components", bits([value.width, value.height]))
}
