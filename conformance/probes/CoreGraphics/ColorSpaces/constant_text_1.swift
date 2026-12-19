// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_constant_text_1(_ r: Recorder) {
    r.record("displayP3", CGColorSpace.displayP3 as String)
    r.record("displayP3_HLG", CGColorSpace.displayP3_HLG as String)
    r.record("displayP3_PQ_EOTF", CGColorSpace.displayP3_PQ_EOTF as String)
    r.record("extendedLinearDisplayP3", CGColorSpace.extendedLinearDisplayP3 as String)
    r.record("linearSRGB", CGColorSpace.linearSRGB as String)
    r.record("extendedLinearSRGB", CGColorSpace.extendedLinearSRGB as String)
    r.record("linearGray", CGColorSpace.linearGray as String)
}
