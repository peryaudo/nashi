// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGContext_setStrokeColorSpace(_ r: Recorder) {
    let _: (CGContext) -> (CGColorSpace) -> Void = CGContext.setStrokeColorSpace
    r.record("compiles", true)
}
