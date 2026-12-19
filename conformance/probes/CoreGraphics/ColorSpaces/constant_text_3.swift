// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_constant_text_3(_ r: Recorder) {
    r.record("dcip3", CGColorSpace.dcip3 as String)
    r.record("itur_709", CGColorSpace.itur_709 as String)
    r.record("rommrgb", CGColorSpace.rommrgb as String)
    r.record("itur_2020", CGColorSpace.itur_2020 as String)
    r.record("itur_2020_HLG", CGColorSpace.itur_2020_HLG as String)
    r.record("itur_2020_PQ_EOTF", CGColorSpace.itur_2020_PQ_EOTF as String)
    r.record("extendedLinearITUR_2020", CGColorSpace.extendedLinearITUR_2020 as String)
}
