// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgvector_init_cgfloat_0(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    let value = CGVector(dx: CGFloat(2.5), dy: CGFloat(4.25))
    r.record("components", bits([value.dx, value.dy]))
}
