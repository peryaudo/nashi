// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_divide_unrecognized_2(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 16) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let value = CGRect(x: 2, y: 3, width: 8, height: 6)
    let raw: UInt32 = UInt32.max
    if let edge = CGRectEdge(rawValue: raw) {
        r.record("raw", edge.rawValue)
        let result = value.divided(atDistance: 2, from: edge)
        r.record("slice", components(result.slice))
        r.record("remainder", components(result.remainder))
    } else {
        r.record("constructed", false)
    }
}
