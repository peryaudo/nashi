// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_null_like_y_derived(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let value = CGRect(x: 1, y: CGFloat.infinity, width: 2, height: 3)
    r.record("dimensions", bits([value.width, value.height]))
    r.record("coordinates", bits([value.minX, value.midX, value.maxX, value.minY, value.midY, value.maxY]))
}
