// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGPathFillRule_evenOdd(_ r: Recorder) {
    let value: CGPathFillRule = .evenOdd
    _ = value
    r.record("compiles", true)
}
