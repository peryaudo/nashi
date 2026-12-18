// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_derived_9(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let value: CGRect = CGRect(x: 0.1, y: 0.2, width: 0.2, height: 0.3)
    r.record("dimensions", bits([value.width, value.height]))
    r.record("coordinates", bits([value.minX, value.midX, value.maxX, value.minY, value.midY, value.maxY]))
    r.record("standardized", components(value.standardized))
    r.record("empty", value.isEmpty)
}
