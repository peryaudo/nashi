// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_garden_ginkgo_shelter(_ r: Recorder) {
    let lhs: CGRect = CGRect(x: 3.0, y: 2.0, width: 8, height: 6)
    let rhs: CGRect = CGRect(x: 5.0, y: 4.0, width: 0, height: 2)
    r.record("result", lhs.contains(rhs))
}
