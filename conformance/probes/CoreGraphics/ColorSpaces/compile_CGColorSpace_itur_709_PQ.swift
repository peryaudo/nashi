// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_itur_709_PQ(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.itur_709_PQ }
    r.record("compiled", true)
}
