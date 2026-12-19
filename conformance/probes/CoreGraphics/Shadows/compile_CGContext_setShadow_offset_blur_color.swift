// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Shadows_compile_CGContext_setShadow_offset_blur_color(_ r: Recorder) {
    let f: (CGContext) -> (CGSize, CGFloat, CGColor?) -> Void = CGContext.setShadow
    _ = f
    r.record("compiles", true)
}
