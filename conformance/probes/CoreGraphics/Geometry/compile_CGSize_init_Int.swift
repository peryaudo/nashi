// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGSize_init_Int(_ r: Recorder) {
    let _: (Int, Int) -> CGSize = CGSize.init(width:height:)
    r.record("compiled", true)
}
