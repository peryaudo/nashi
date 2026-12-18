// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_translateBy_x_y(_ r: Recorder) {
    let call: (CGContext, CGFloat, CGFloat) -> Void = { value, a0, a1 in value.translateBy(x: a0, y: a1) }
    _ = call
    r.record("compiles", true)
}
