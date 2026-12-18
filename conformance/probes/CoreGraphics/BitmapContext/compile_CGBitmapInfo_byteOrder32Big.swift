// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGBitmapInfo_byteOrder32Big(_ r: Recorder) {
    let value: CGBitmapInfo = CGBitmapInfo.byteOrder32Big
    _ = value
    r.record("compiles", true)
}
