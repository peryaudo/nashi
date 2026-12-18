// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_cedar_shelter(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: 3.0, y: 2.0, width: 8, height: 6)
    let rhs: CGRect = CGRect(x: 8.0, y: 6.0, width: 6, height: 4)
    r.record("result", lhs.intersects(rhs))
}
