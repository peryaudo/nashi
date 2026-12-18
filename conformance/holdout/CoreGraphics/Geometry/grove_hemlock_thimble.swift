// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_grove_hemlock_thimble(_ r: Recorder) {
    let lhs: CGRect = .infinite
    let rhs: CGRect = CGRect(x: -5, y: -7, width: 3, height: 9)
    r.record("result", lhs.equalTo(rhs))
    r.record("equal", lhs == rhs)
}
