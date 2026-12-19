// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_combined_nonfinite_derived(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    let values: [CGRect] = [
        CGRect(x: -CGFloat.infinity, y: 0, width: CGFloat.infinity, height: 1),
        CGRect(x: 0, y: -CGFloat.infinity, width: 1, height: CGFloat.infinity)
    ]
    for (index, value) in values.enumerated() {
        r.record("dimensions_\(index)", bits([value.width, value.height]))
        r.record("coordinates_\(index)", bits([value.minX, value.midX, value.maxX, value.minY, value.midY, value.maxY]))
    }
}
