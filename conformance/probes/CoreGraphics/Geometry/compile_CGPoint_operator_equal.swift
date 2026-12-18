// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_operator_equal(_ r: Recorder) {
    let _: (CGPoint, CGPoint) -> Bool = (==)
    r.record("compiled", true)
}
