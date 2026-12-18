// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGVector_init_Int(_ r: Recorder) {
    let _: (Int, Int) -> CGVector = CGVector.init(dx:dy:)
    r.record("compiled", true)
}
