// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgpoint_equality_3(_ r: Recorder) {
    let lhs = CGPoint(x: 2, y: 3)
    let rhs = CGPoint(x: 3, y: 2)
    r.record("equal", lhs == rhs)
    r.record("equalTo", lhs.equalTo(rhs))
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
    var hasher = Hasher()
    hasher.combine(lhs.x)
    hasher.combine(lhs.y)
    r.record("componentHash", hasher.finalize() == lhs.hashValue)
}
