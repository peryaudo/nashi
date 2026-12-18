// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_setAlpha(_ r: Recorder) {
    let call: (CGContext, CGFloat) -> Void = { value, a0 in value.setAlpha(a0) }
    _ = call
    r.record("compiles", true)
}
