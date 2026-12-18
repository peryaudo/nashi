// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_equalTo_8(_ r: Recorder) {
    let lhs: CGRect = .null
    let rhs: CGRect = .null
    r.record("result", lhs.equalTo(rhs))
    r.record("equal", lhs == rhs)
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
}
