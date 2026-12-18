// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_equality_2(_ r: Recorder) {
    let lhs = CGPoint(x: CGFloat.nan, y: 1)
    let rhs = CGPoint(x: CGFloat.nan, y: 1)
    r.record("equal", lhs == rhs)
    r.record("equalTo", lhs.equalTo(rhs))
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
    var hasher = Hasher()
    hasher.combine(lhs.x)
    hasher.combine(lhs.y)
    r.record("componentHash", hasher.finalize() == lhs.hashValue)
}
