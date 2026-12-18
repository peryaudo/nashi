// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_fillPath_using(_ r: Recorder) {
    let call: (CGContext, CGPathFillRule) -> Void = { value, a0 in value.fillPath(using: a0) }
    _ = call
    r.record("compiles", true)
}
