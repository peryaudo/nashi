// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_init_double_0(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    let value = CGSize(width: Double(1.25), height: Double(-2.5))
    r.record("components", bits([value.width, value.height]))
}
