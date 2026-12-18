// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgvector_equality_0(_ r: Recorder) {
    let lhs = CGVector(dx: 2, dy: 3)
    let rhs = CGVector(dx: 2, dy: 3)
    r.record("equal", lhs == rhs)
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
    var hasher = Hasher()
    hasher.combine(lhs.dx)
    hasher.combine(lhs.dy)
    r.record("componentHash", hasher.finalize() == lhs.hashValue)
}
