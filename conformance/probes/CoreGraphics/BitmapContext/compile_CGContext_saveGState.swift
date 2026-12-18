// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_saveGState(_ r: Recorder) {
    let call: (CGContext) -> Void = { value in value.saveGState() }
    _ = call
    r.record("compiles", true)
}
