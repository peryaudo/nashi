// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_colorSpace(_ r: Recorder) {
    let read: (CGContext) -> CGColorSpace? = { value in value.colorSpace }
    _ = read
    r.record("compiles", true)
}
