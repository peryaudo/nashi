// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.init(gray:alpha:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_init_gray_alpha(_ r: Recorder) {
    let _: (CGFloat, CGFloat) -> CGColor = CGColor.init(gray:alpha:)
    r.record("compiled", true)
}
