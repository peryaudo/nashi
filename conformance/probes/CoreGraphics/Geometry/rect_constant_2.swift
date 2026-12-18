// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_constant_2(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let value = CGRect(origin: CGPoint(x: -3, y: 6), size: CGSize(width: -8, height: 4))
    r.record("components", components(value))
    r.record("classification", [value.isNull, value.isInfinite, value.isEmpty])
}
