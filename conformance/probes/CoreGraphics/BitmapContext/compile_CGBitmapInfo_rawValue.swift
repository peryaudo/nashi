// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGBitmapInfo_rawValue(_ r: Recorder) {
    let read: (CGBitmapInfo) -> UInt32 = { value in value.rawValue }
    _ = read
    r.record("compiles", true)
}
