// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_nonfinite_inset(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let values: [CGRect] = [
        CGRect(x: -CGFloat.infinity, y: 3.25, width: 8, height: 6),
        CGRect(x: 2.25, y: -CGFloat.infinity, width: 8, height: 6),
        CGRect(x: CGFloat.nan, y: 3.25, width: 8, height: 6),
        CGRect(x: 2.25, y: CGFloat.nan, width: 8, height: 6),
        CGRect(x: 2.25, y: 3.25, width: CGFloat.infinity, height: 6),
        CGRect(x: 2.25, y: 3.25, width: -CGFloat.infinity, height: 6),
        CGRect(x: 2.25, y: 3.25, width: 8, height: CGFloat.infinity),
        CGRect(x: 2.25, y: 3.25, width: 8, height: -CGFloat.infinity)
    ]
    for (index, value) in values.enumerated() {
        r.record("smaller_\(index)", components(value.insetBy(dx: 0.5, dy: 1)))
        r.record("larger_\(index)", components(value.insetBy(dx: -2, dy: -3)))
    }
}
