// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_intersects(_ r: Recorder) {
    let _: (CGRect, CGRect) -> Bool = { $0.intersects($1) }
    r.record("compiled", true)
}
