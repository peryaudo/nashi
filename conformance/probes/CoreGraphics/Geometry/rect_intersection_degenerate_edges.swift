// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_intersection_degenerate_edges(_ r: Recorder) {
    func components(_ value: CGRect) -> [String] {
        [value.origin.x, value.origin.y, value.size.width, value.size.height].map {
            String(Double($0).bitPattern, radix: 16)
        }
    }
    let ordinary = CGRect(x: 2, y: 3, width: 8, height: 6)
    let cases: [(CGRect, CGRect)] = [
        (ordinary, CGRect(x: 4, y: 5, width: 0, height: 2)),
        (.zero, .zero),
        (ordinary, CGRect(x: 2, y: 4, width: 0, height: 2)),
        (ordinary, CGRect(x: 10, y: 4, width: 0, height: 2)),
        (ordinary, CGRect(x: 4, y: 3, width: 2, height: 0)),
        (ordinary, CGRect(x: 4, y: 9, width: 2, height: 0)),
        (ordinary, CGRect(x: 2, y: 3, width: 0, height: 0)),
        (CGRect(x: 4, y: 4, width: 0, height: 3), CGRect(x: 4, y: 5, width: 0, height: 3))
    ]
    r.record("forward", cases.map { components($0.0.intersection($0.1)) })
    r.record("reverse", cases.map { components($0.1.intersection($0.0)) })
}
