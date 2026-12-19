// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_constant_text_4(_ r: Recorder) {
    r.record("coreMedia709", CGColorSpace.coreMedia709 as String)
    r.record("displayP3_PQ", CGColorSpace.displayP3_PQ as String)
    r.record("extendedDisplayP3", CGColorSpace.extendedDisplayP3 as String)
    r.record("extendedITUR_2020", CGColorSpace.extendedITUR_2020 as String)
    r.record("itur_2020_PQ", CGColorSpace.itur_2020_PQ as String)
    r.record("itur_2020_sRGBGamma", CGColorSpace.itur_2020_sRGBGamma as String)
    r.record("itur_2100_HLG", CGColorSpace.itur_2100_HLG as String)
}
