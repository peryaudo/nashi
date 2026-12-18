// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_larch_shelter(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: 3.0, y: 2.0, width: 8, height: 6)
    let rhs: CGRect = CGRect(x: 11.0, y: 8.0, width: -8, height: -6)
    r.record("result", lhs.equalTo(rhs))
    r.record("equal", lhs == rhs)
    r.record("matchingHashes", lhs == rhs ? lhs.hashValue == rhs.hashValue : false)
}
