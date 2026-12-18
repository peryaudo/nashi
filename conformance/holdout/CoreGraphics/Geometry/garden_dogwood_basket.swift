// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_dogwood_basket(_ r: Recorder) {
    let lhs = CGPoint(x: 7, y: 9)
    let rhs = CGPoint(x: 7, y: 9)
    r.record("equal", lhs == rhs)
    r.record("equalTo", lhs.equalTo(rhs))
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
    var hasher = Hasher()
    hasher.combine(lhs.x)
    hasher.combine(lhs.y)
    r.record("componentHash", hasher.finalize() == lhs.hashValue)
}
