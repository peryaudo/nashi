// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_ctm(_ r: Recorder) {
    let read: (CGContext) -> CGAffineTransform = { value in value.ctm }
    _ = read
    r.record("compiles", true)
}
