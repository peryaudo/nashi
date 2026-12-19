// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_constant_text_2(_ r: Recorder) {
    r.record("extendedLinearGray", CGColorSpace.extendedLinearGray as String)
    r.record("genericCMYK", CGColorSpace.genericCMYK as String)
    r.record("genericRGBLinear", CGColorSpace.genericRGBLinear as String)
    r.record("genericXYZ", CGColorSpace.genericXYZ as String)
    r.record("genericLab", CGColorSpace.genericLab as String)
    r.record("acescgLinear", CGColorSpace.acescgLinear as String)
    r.record("adobeRGB1998", CGColorSpace.adobeRGB1998 as String)
}
