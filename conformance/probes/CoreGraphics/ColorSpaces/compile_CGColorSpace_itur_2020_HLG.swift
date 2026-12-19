// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_itur_2020_HLG(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.itur_2020_HLG }
    r.record("compiled", true)
}
