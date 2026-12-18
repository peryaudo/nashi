// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_offsetBy_infinite_large_negative(_ r: Recorder) {
    let value: CGRect = .infinite
    let result = value.offsetBy(dx: -1e307, dy: 0)
    let components = [result.origin.x, result.origin.y, result.size.width, result.size.height]
    r.record("result", components.map { String(Double($0).bitPattern, radix: 16) })
}
