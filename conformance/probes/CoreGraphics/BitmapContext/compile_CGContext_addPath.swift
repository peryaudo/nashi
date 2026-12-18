// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_addPath(_ r: Recorder) {
    let call: (CGContext, CGPath) -> Void = { value, a0 in value.addPath(a0) }
    _ = call
    r.record("compiles", true)
}
