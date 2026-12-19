// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_setFillColor_components(_ r: Recorder) {
    let _: (CGContext) -> (UnsafePointer<CGFloat>) -> Void = CGContext.setFillColor(_:)
    r.record("compiles", true)
}
