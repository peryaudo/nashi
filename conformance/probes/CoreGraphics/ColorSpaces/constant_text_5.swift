// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_constant_text_5(_ r: Recorder) {
    r.record("itur_2100_PQ", CGColorSpace.itur_2100_PQ as String)
    r.record("itur_709_HLG", CGColorSpace.itur_709_HLG as String)
    r.record("itur_709_PQ", CGColorSpace.itur_709_PQ as String)
    r.record("linearDisplayP3", CGColorSpace.linearDisplayP3 as String)
    r.record("linearITUR_2020", CGColorSpace.linearITUR_2020 as String)
    r.record("sRGB", CGColorSpace.sRGB as String)
    r.record("extendedSRGB", CGColorSpace.extendedSRGB as String)
}
