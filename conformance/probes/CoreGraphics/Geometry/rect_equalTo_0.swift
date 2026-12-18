// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_equalTo_0(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: 2, y: 3, width: 8, height: 6)
    let rhs: CGRect = CGRect(x: 7, y: 7, width: 6, height: 4)
    r.record("result", lhs.equalTo(rhs))
    r.record("equal", lhs == rhs)
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
}
