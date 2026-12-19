// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_displayP3_PQ_EOTF(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.displayP3_PQ_EOTF }
    r.record("compiled", true)
}
