// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_intersects_infinite_outside_bounds(_ r: Recorder) {
    let lhs: CGRect = .infinite
    let rhs: CGRect = CGRect(x: 1.6e308, y: 0, width: 1e307, height: 1)
    r.record("result", lhs.intersects(rhs))
}
