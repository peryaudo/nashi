// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_intersects_5(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: 2, y: 3, width: 8, height: 6)
    let rhs: CGRect = .zero
    r.record("result", lhs.intersects(rhs))
}
