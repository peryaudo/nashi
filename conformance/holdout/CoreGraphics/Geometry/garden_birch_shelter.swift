// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_birch_shelter(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 17.0) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let lhs: CGRect = CGRect(x: 1.0, y: -1.0, width: 1, height: 1)
    let rhs: CGRect = CGRect(x: 1.1, y: -0.9, width: 0.2, height: 0.2)
    r.record("result", components(lhs.intersection(rhs)))
}
