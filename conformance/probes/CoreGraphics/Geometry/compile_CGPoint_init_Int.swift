// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_init_Int(_ r: Recorder) {
    let _: (Int, Int) -> CGPoint = CGPoint.init(x:y:)
    r.record("compiled", true)
}
