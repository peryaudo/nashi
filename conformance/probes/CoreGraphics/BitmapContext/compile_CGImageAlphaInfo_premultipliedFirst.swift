// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGImageAlphaInfo_premultipliedFirst(_ r: Recorder) {
    let value: CGImageAlphaInfo = .premultipliedFirst
    _ = value
    r.record("compiles", true)
}
