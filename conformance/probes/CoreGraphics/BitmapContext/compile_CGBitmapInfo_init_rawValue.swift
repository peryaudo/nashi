// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGBitmapInfo_init_rawValue(_ r: Recorder) {
    let call: (UInt32) -> CGBitmapInfo = { a0 in CGBitmapInfo(rawValue: a0) }
    _ = call
    r.record("compiles", true)
}
