// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_meadow_branch_sundial(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    var value = CGVector()
    value.dx = 0.0
    value.dy = -0.0
    r.record("components", bits([value.dx, value.dy]))
}
