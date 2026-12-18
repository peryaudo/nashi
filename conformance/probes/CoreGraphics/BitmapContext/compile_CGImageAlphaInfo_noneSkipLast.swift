// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGImageAlphaInfo_noneSkipLast(_ r: Recorder) {
    let value: CGImageAlphaInfo = .noneSkipLast
    _ = value
    r.record("compiles", true)
}
