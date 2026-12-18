// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_resetClip(_ r: Recorder) {
    let call: (CGContext) -> Void = { value in value.resetClip() }
    _ = call
    r.record("compiles", true)
}
