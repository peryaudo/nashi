// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGMutablePath_addRect_transform(_ r: Recorder) {
    let call: (CGMutablePath, CGRect, CGAffineTransform) -> Void = { value, a0, a1 in value.addRect(a0, transform: a1) }
    _ = call
    r.record("compiles", true)
}
