// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_null_like_y_offset(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let value = CGRect(x: 1, y: CGFloat.infinity, width: 2, height: 3)
    r.record("translated", components(value.offsetBy(dx: 4, dy: -2)))
    r.record("zero", components(value.offsetBy(dx: 0, dy: 0)))
}
