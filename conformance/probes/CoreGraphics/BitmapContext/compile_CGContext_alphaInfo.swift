// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_alphaInfo(_ r: Recorder) {
    let read: (CGContext) -> CGImageAlphaInfo = { value in value.alphaInfo }
    _ = read
    r.record("compiles", true)
}
