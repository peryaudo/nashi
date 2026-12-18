// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGImageAlphaInfo_premultipliedLast(_ r: Recorder) {
    let value: CGImageAlphaInfo = .premultipliedLast
    _ = value
    r.record("compiles", true)
}
