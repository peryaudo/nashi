// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_intersection_nan_pair(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: 2, y: 3, width: CGFloat.nan, height: 6)
    let rhs: CGRect = CGRect(x: 2, y: 3, width: CGFloat.nan, height: 6)
    let result = lhs.intersection(rhs)
    let components = [result.origin.x, result.origin.y, result.size.width, result.size.height]
    r.record("result", components.map { String(Double($0).bitPattern, radix: 16) })
}
