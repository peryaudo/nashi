// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGColorSpace_init_patternBaseSpace(_ r: Recorder) {
    let _: (CGColorSpace?) -> CGColorSpace? = CGColorSpace.init(patternBaseSpace:)
    r.record("compiles", true)
}
