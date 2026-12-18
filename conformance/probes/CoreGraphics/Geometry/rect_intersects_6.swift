// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_intersects_6(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: 10, y: 9, width: -8, height: -6)
    let rhs: CGRect = .null
    r.record("result", lhs.intersects(rhs))
}
