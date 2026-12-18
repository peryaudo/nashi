// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_intersects_8(_ r: Recorder) {
    let lhs: CGRect = .null
    let rhs: CGRect = .null
    r.record("result", lhs.intersects(rhs))
}
