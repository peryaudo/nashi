// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_combined_nonfinite_standardized(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let values: [CGRect] = [
        CGRect(x: -CGFloat.infinity, y: 0, width: CGFloat.infinity, height: 1),
        CGRect(x: 0, y: -CGFloat.infinity, width: 1, height: CGFloat.infinity)
    ]
    r.record("results", values.map { value in components(value.standardized) })
}
