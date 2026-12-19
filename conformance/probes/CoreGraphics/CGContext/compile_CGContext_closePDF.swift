// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_closePDF(_ r: Recorder) {
    let _: (CGContext) -> () -> Void = CGContext.closePDF
    r.record("compiles", true)
}
