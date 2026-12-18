// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_divided(_ r: Recorder) {
    let _: (CGRect, CGFloat, CGRectEdge) -> (slice: CGRect, remainder: CGRect) = { $0.divided(atDistance: $1, from: $2) }
    r.record("compiled", true)
}
