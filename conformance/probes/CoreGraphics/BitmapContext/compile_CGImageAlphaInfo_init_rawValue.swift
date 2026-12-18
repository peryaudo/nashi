// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGImageAlphaInfo_init_rawValue(_ r: Recorder) {
    let call: (UInt32) -> CGImageAlphaInfo? = { a0 in CGImageAlphaInfo(rawValue: a0) }
    _ = call
    r.record("compiles", true)
}
