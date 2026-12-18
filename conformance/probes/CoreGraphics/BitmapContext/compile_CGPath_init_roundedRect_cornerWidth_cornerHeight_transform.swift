// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGPath_init_roundedRect_cornerWidth_cornerHeight_transform(_ r: Recorder) {
    let call: (CGRect, CGFloat, CGFloat, UnsafePointer<CGAffineTransform>?) -> CGPath = { a0, a1, a2, a3 in CGPath(roundedRect: a0, cornerWidth: a1, cornerHeight: a2, transform: a3) }
    _ = call
    r.record("compiles", true)
}
