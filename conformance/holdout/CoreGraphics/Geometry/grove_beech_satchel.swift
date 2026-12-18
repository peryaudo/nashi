// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_grove_beech_satchel(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: -5, y: -7, width: CGFloat.nan, height: 9)
    let rhs: CGRect = CGRect(x: -5, y: -7, width: 3, height: 9)
    r.record("result", lhs.intersects(rhs))
}
