// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_init_double_1(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    let value = CGPoint(x: Double(-0.0), y: Double(0.0))
    r.record("components", bits([value.x, value.y]))
}
