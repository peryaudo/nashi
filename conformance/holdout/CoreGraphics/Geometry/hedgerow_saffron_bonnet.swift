// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_hedgerow_saffron_bonnet(_ r: Recorder) {
    let lhs: CGRect = .infinite
    let rhs = CGRect(x: -1.6e308, y: 1, width: 1e307, height: 2)
    let result = lhs.union(rhs)
    let components = [result.origin.x, result.origin.y, result.size.width, result.size.height]
    r.record("result", components.map { String(Double($0).bitPattern, radix: 16) })
}
