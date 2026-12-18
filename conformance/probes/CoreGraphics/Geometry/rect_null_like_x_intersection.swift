// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_null_like_x_intersection(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let value = CGRect(x: CGFloat.infinity, y: 1, width: 2, height: 3)
    let other = CGRect(x: 2, y: 3, width: 4, height: 5)
    r.record("left", components(value.intersection(other)))
    r.record("right", components(other.intersection(value)))
    r.record("canonicalNull", components(value.intersection(.null)))
}
