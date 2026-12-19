// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_setStrokeColor_components(_ r: Recorder) {
    let _: (CGContext) -> (UnsafePointer<CGFloat>) -> Void = CGContext.setStrokeColor(_:)
    r.record("compiles", true)
}
