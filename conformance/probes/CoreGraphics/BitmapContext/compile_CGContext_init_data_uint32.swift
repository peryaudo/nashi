// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_init_data_uint32(_ r: Recorder) {
    let call: (UnsafeMutableRawPointer?, Int, Int, Int, Int, CGColorSpace, UInt32) -> CGContext? = { a0, a1, a2, a3, a4, a5, a6 in CGContext(data: a0, width: a1, height: a2, bitsPerComponent: a3, bytesPerRow: a4, space: a5, bitmapInfo: a6) }
    _ = call
    r.record("compiles", true)
}
