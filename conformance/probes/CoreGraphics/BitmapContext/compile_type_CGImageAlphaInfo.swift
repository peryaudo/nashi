// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_type_CGImageAlphaInfo(_ r: Recorder) {
    let type: CGImageAlphaInfo.Type = CGImageAlphaInfo.self
    _ = type
    r.record("compiles", true)
}
