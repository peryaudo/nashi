// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgvector_zero(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    for (index, value) in ([CGVector(), .zero, CGVector(dx: 0, dy: 0)]).enumerated() {
        r.record("components_\(index)", bits([value.dx, value.dy]))
    }
}
