// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_genericXYZ(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.genericXYZ }
    r.record("compiled", true)
}
