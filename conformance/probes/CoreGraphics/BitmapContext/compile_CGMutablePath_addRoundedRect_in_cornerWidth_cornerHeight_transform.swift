// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGMutablePath_addRoundedRect_in_cornerWidth_cornerHeight_transform(_ r: Recorder) {
    let call: (CGMutablePath, CGRect, CGFloat, CGFloat, CGAffineTransform) -> Void = { value, a0, a1, a2, a3 in value.addRoundedRect(in: a0, cornerWidth: a1, cornerHeight: a2, transform: a3) }
    _ = call
    r.record("compiles", true)
}
