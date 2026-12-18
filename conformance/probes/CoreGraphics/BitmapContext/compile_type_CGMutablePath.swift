// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_type_CGMutablePath(_ r: Recorder) {
    let type: CGMutablePath.Type = CGMutablePath.self
    _ = type
    r.record("compiles", true)
}
