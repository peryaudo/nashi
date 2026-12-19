// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGContext_makeImage(_ r: Recorder) {
    let _: (CGContext) -> CGImage? = { $0.makeImage() }
    r.record("compiles", true)
}
