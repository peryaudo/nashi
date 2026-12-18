// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_equalTo_infinite_reversed(_ r: Recorder) {
    let lhs: CGRect = .infinite
    let rhs: CGRect = CGRect(x: 10, y: 9, width: -8, height: -6)
    r.record("result", lhs.equalTo(rhs))
    r.record("equal", lhs == rhs)
}
