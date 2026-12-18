// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_type_CGPathFillRule(_ r: Recorder) {
    let type: CGPathFillRule.Type = CGPathFillRule.self
    _ = type
    r.record("compiles", true)
}
