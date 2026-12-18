// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_hash_components(_ r: Recorder) {
    for (index, value) in ([CGRect(x: 1, y: 2, width: 3, height: 4), CGRect(x: 4, y: 6, width: -3, height: -4), .zero, .null, .infinite]).enumerated() {
        var hasher = Hasher()
        hasher.combine(value.origin)
        hasher.combine(value.size)
        r.record("componentHash_\(index)", hasher.finalize() == value.hashValue)
    }
}
