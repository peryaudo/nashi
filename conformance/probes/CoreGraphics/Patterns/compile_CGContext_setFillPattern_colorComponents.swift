// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Patterns_compile_CGContext_setFillPattern_colorComponents(_ r: Recorder) {
    let _: (CGContext) -> (CGPattern, UnsafePointer<CGFloat>) -> Void = CGContext.setFillPattern
    r.record("compiles", true)
}
