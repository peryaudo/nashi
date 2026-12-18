// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_intersects_3(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: 2, y: 3, width: 8, height: 6)
    let rhs: CGRect = CGRect(x: 20, y: 20, width: 2, height: 2)
    r.record("result", lhs.intersects(rhs))
}
