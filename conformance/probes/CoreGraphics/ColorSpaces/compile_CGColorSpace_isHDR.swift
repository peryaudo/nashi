// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_isHDR(_ r: Recorder) {
    let _: (CGColorSpace) -> Bool = { $0.isHDR() }
    r.record("compiled", true)
}
