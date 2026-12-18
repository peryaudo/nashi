// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_bitsPerComponent(_ r: Recorder) {
    let read: (CGContext) -> Int = { value in value.bitsPerComponent }
    _ = read
    r.record("compiles", true)
}
