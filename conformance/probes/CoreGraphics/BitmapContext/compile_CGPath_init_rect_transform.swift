// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_CGPath_init_rect_transform(_ r: Recorder) {
    let call: (CGRect, UnsafePointer<CGAffineTransform>?) -> CGPath = { a0, a1 in CGPath(rect: a0, transform: a1) }
    _ = call
    r.record("compiles", true)
}
