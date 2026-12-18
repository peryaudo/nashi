// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.init(genericGrayGamma2_2Gray:alpha:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_init_genericGrayGamma2_2Gray_alpha(_ r: Recorder) {
    let _: (CGFloat, CGFloat) -> CGColor = CGColor.init(genericGrayGamma2_2Gray:alpha:)
    r.record("compiled", true)
}
