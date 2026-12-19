// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGPattern_init_info_bounds_matrix_xStep_yStep_tiling_isColored_callbacks(_ r: Recorder) {
    let _: (UnsafeMutableRawPointer?, CGRect, CGAffineTransform, CGFloat, CGFloat, CGPatternTiling, Bool, UnsafePointer<CGPatternCallbacks>) -> CGPattern? = CGPattern.init(info:bounds:matrix:xStep:yStep:tiling:isColored:callbacks:)
    r.record("compiles", true)
}
