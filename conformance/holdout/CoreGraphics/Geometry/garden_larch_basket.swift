// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_larch_basket(_ r: Recorder) {
    let lhs = CGSize(width: 7, height: 9)
    let rhs = CGSize(width: 7, height: 9)
    r.record("equal", lhs == rhs)
    r.record("equalTo", lhs.equalTo(rhs))
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
    var hasher = Hasher()
    hasher.combine(lhs.width)
    hasher.combine(lhs.height)
    r.record("componentHash", hasher.finalize() == lhs.hashValue)
}
