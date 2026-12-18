// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_equalTo(_ r: Recorder) {
    let _: (CGPoint, CGPoint) -> Bool = { $0.equalTo($1) }
    r.record("compiled", true)
}
