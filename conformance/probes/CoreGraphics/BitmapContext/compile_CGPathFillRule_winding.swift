// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGPathFillRule_winding(_ r: Recorder) {
    let value: CGPathFillRule = .winding
    _ = value
    r.record("compiles", true)
}
