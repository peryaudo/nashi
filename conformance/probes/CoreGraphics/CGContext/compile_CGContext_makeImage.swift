// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_makeImage(_ r: Recorder) {
    let _: (CGContext) -> () -> CGImage? = CGContext.makeImage
    r.record("compiles", true)
}
