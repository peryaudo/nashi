// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGBlendMode_normal(_ r: Recorder) {
    let value: CGBlendMode = .normal
    _ = value
    r.record("compiles", true)
}
