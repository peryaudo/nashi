// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_constant_text_6(_ r: Recorder) {
    r.record("genericGrayGamma2_2", CGColorSpace.genericGrayGamma2_2 as String)
    r.record("extendedGray", CGColorSpace.extendedGray as String)
}
