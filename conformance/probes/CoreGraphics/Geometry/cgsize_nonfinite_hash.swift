// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_cgsize_nonfinite_hash(_ r: Recorder) {
    let values: [CGSize] = [
        CGSize(width: CGFloat.infinity, height: 3),
        CGSize(width: -CGFloat.infinity, height: 3),
        CGSize(width: 2, height: CGFloat.infinity),
        CGSize(width: 2, height: -CGFloat.infinity),
        CGSize(width: 2, height: CGFloat.nan)
    ]
    for (index, value) in values.enumerated() {
        var hasher = Hasher()
        hasher.combine(value.width)
        hasher.combine(value.height)
        r.record("componentHash_\(index)", hasher.finalize() == value.hashValue)
    }
}
