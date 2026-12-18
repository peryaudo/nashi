// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGBlendMode_copy(_ r: Recorder) {
    let value: CGBlendMode = .copy
    _ = value
    r.record("compiles", true)
}
