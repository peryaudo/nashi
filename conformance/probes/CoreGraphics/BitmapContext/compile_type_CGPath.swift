// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_type_CGPath(_ r: Recorder) {
    let type: CGPath.Type = CGPath.self
    _ = type
    r.record("compiles", true)
}
