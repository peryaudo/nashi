// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_tamarack_lantern(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 17.0) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let lhs: CGRect = CGRect(x: 3.0, y: 2.0, width: 8, height: 6)
    let rhs: CGRect = CGRect(x: 8.0, y: 6.0, width: 6, height: 4)
    r.record("result", components(lhs.intersection(rhs)))
}
