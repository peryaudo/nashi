// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_equality_0(_ r: Recorder) {
    let lhs = CGSize(width: 2, height: 3)
    let rhs = CGSize(width: 2, height: 3)
    r.record("equal", lhs == rhs)
    r.record("equalTo", lhs.equalTo(rhs))
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
    var hasher = Hasher()
    hasher.combine(lhs.width)
    hasher.combine(lhs.height)
    r.record("componentHash", hasher.finalize() == lhs.hashValue)
}
