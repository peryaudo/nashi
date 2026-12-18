// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_contains_point(_ r: Recorder) {
    let _: (CGRect, CGPoint) -> Bool = { $0.contains($1) }
    r.record("compiled", true)
}
