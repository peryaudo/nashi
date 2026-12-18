// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_fillEllipse_in(_ r: Recorder) {
    let call: (CGContext, CGRect) -> Void = { value, a0 in value.fillEllipse(in: a0) }
    _ = call
    r.record("compiles", true)
}
