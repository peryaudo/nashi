// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_setStrokePattern_colorComponents(_ r: Recorder) {
    let _: (CGContext) -> (CGPattern, UnsafePointer<CGFloat>) -> Void = CGContext.setStrokePattern(_:colorComponents:)
    r.record("compiles", true)
}
