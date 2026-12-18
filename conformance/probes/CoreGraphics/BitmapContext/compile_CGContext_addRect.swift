// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_addRect(_ r: Recorder) {
    let call: (CGContext, CGRect) -> Void = { value, a0 in value.addRect(a0) }
    _ = call
    r.record("compiles", true)
}
