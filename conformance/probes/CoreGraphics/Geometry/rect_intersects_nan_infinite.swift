// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_intersects_nan_infinite(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: 2, y: 3, width: CGFloat.nan, height: 6)
    let rhs: CGRect = .infinite
    r.record("result", lhs.intersects(rhs))
}
