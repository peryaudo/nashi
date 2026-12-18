// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_equalTo_12(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: 0, y: 0, width: 1, height: 1)
    let rhs: CGRect = CGRect(x: 0.1, y: 0.1, width: 0.2, height: 0.2)
    r.record("result", lhs.equalTo(rhs))
    r.record("equal", lhs == rhs)
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
}
