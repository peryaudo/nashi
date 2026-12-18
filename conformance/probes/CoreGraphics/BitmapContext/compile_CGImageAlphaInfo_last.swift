// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGImageAlphaInfo_last(_ r: Recorder) {
    let value: CGImageAlphaInfo = .last
    _ = value
    r.record("compiles", true)
}
