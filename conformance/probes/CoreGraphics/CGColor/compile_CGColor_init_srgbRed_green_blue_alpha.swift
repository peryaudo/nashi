// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.init(srgbRed:green:blue:alpha:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_init_srgbRed_green_blue_alpha(_ r: Recorder) {
    let _: (CGFloat, CGFloat, CGFloat, CGFloat) -> CGColor = CGColor.init(srgbRed:green:blue:alpha:)
    r.record("compiled", true)
}
