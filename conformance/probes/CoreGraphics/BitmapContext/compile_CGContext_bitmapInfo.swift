// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_bitmapInfo(_ r: Recorder) {
    let read: (CGContext) -> CGBitmapInfo = { value in value.bitmapInfo }
    _ = read
    r.record("compiles", true)
}
