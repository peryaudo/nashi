// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_addLine_to(_ r: Recorder) {
    let call: (CGContext, CGPoint) -> Void = { value, a0 in value.addLine(to: a0) }
    _ = call
    r.record("compiles", true)
}
