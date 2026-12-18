// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_fill_rects(_ r: Recorder) {
    let call: (CGContext, [CGRect]) -> Void = { value, a0 in value.fill(a0) }
    _ = call
    r.record("compiles", true)
}
