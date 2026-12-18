// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_zero(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    for (index, value) in ([CGPoint(), .zero, CGPoint(x: 0, y: 0)]).enumerated() {
        r.record("components_\(index)", bits([value.x, value.y]))
    }
}
