// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_initializer_space_comparison(_ r: Recorder) {
    let gray = CGColor(gray: 0.3, alpha: 0.7)
    let gamma = CGColor(genericGrayGamma2_2Gray: 0.3, alpha: 0.7)
    let rgb = CGColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7)
    let standard = CGColor(srgbRed: 0.2, green: 0.4, blue: 0.6, alpha: 0.7)
    r.record("graySpaceEqual", gray.colorSpace == gamma.colorSpace)
    r.record("rgbSpaceEqual", rgb.colorSpace == standard.colorSpace)
}
