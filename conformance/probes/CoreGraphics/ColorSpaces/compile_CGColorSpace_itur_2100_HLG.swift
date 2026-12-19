// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_itur_2100_HLG(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.itur_2100_HLG }
    r.record("compiled", true)
}
