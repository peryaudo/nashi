// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_init_CGFloat(_ r: Recorder) {
    let _: (CGFloat, CGFloat) -> CGPoint = CGPoint.init(x:y:)
    r.record("compiled", true)
}
