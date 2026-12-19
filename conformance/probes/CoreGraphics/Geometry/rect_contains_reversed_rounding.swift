// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_rect_contains_reversed_rounding(_ r: Recorder) {
    let value = CGRect(x: 0.1, y: 0.1, width: -0.7, height: -0.7)
    let farEdge = CGFloat(0.1) + CGFloat(-0.7) + CGFloat(0.7)
    let arguments = [
        CGRect(x: 0, y: 0, width: farEdge, height: farEdge),
        CGRect(x: 0, y: 0, width: 0.1, height: 0.1)
    ]
    r.record("contained", arguments.map { value.contains($0) })
}
