// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_nonfinite_intersects_rect(_ r: Recorder) {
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
    let others: [CGRect] = [
        CGRect(x: 3, y: 4, width: 2, height: 3),
        CGRect(x: -5, y: -4, width: 2, height: 3),
        .null, .infinite
    ]
    for (index, value) in values.enumerated() {
        r.record("left_\(index)", others.map { value.intersects($0) })
        r.record("right_\(index)", others.map { $0.intersects(value) })
        r.record("self_\(index)", value.intersects(value))
    }
}
