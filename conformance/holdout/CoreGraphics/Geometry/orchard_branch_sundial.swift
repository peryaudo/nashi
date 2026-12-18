// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_orchard_branch_sundial(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    var value = CGVector()
    value.dx = -13.25
    value.dy = 8.5
    r.record("components", bits([value.dx, value.dy]))
}
