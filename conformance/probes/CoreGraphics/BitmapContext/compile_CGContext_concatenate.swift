// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_concatenate(_ r: Recorder) {
    let call: (CGContext, CGAffineTransform) -> Void = { value, a0 in value.concatenate(a0) }
    _ = call
    r.record("compiles", true)
}
