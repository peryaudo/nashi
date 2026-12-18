// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_setFillColor_color(_ r: Recorder) {
    let call: (CGContext, CGColor) -> Void = { value, a0 in value.setFillColor(a0) }
    _ = call
    r.record("compiles", true)
}
