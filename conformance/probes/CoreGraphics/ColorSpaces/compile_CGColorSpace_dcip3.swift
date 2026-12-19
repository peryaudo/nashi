// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_dcip3(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.dcip3 }
    r.record("compiled", true)
}
