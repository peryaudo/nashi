// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGContext_data(_ r: Recorder) {
    let read: (CGContext) -> UnsafeMutableRawPointer? = { value in value.data }
    _ = read
    r.record("compiles", true)
}
