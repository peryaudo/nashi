// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_equality_2(_ r: Recorder) {
    let lhs = CGSize(width: CGFloat.nan, height: 1)
    let rhs = CGSize(width: CGFloat.nan, height: 1)
    r.record("equal", lhs == rhs)
    r.record("equalTo", lhs.equalTo(rhs))
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
    var hasher = Hasher()
    hasher.combine(lhs.width)
    hasher.combine(lhs.height)
    r.record("componentHash", hasher.finalize() == lhs.hashValue)
}
