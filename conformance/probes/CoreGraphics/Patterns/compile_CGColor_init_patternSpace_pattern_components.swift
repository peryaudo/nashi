// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGColor_init_patternSpace_pattern_components(_ r: Recorder) {
    let _: (CGColorSpace, CGPattern, UnsafePointer<CGFloat>) -> CGColor? = CGColor.init(patternSpace:pattern:components:)
    r.record("compiles", true)
}
