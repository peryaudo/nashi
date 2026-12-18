// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_init_int_2(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    let value = CGPoint(x: Int(-12), y: Int(9))
    r.record("components", bits([value.x, value.y]))
}
