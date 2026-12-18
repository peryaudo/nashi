// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_restoreGState(_ r: Recorder) {
    let call: (CGContext) -> Void = { value in value.restoreGState() }
    _ = call
    r.record("compiles", true)
}
