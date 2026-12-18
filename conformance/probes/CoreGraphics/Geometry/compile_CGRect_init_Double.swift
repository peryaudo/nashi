// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_init_Double(_ r: Recorder) {
    let _: (Double, Double, Double, Double) -> CGRect = CGRect.init(x:y:width:height:)
    r.record("compiled", true)
}
