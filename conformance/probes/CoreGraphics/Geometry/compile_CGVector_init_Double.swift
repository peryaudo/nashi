// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGVector_init_Double(_ r: Recorder) {
    let _: (Double, Double) -> CGVector = CGVector.init(dx:dy:)
    r.record("compiled", true)
}
