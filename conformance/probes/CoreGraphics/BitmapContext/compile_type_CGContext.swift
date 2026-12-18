// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_type_CGContext(_ r: Recorder) {
    let type: CGContext.Type = CGContext.self
    _ = type
    r.record("compiles", true)
}
