// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_setBlendMode(_ r: Recorder) {
    let call: (CGContext, CGBlendMode) -> Void = { value, a0 in value.setBlendMode(a0) }
    _ = call
    r.record("compiles", true)
}
