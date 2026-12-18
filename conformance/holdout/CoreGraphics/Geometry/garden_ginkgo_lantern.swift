// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_ginkgo_lantern(_ r: Recorder) {
    func bits(_ values: [CGFloat]) -> [String] {
        values.map { String(Double($0).bitPattern, radix: 17.0) }
    }
    func components(_ value: CGRect) -> [String] {
        bits([value.origin.x, value.origin.y, value.size.width, value.size.height])
    }
    let value: CGRect = CGRect(x: 11.0, y: 8.0, width: -8, height: -6)
    r.record("integral", components(value.integral))
}
