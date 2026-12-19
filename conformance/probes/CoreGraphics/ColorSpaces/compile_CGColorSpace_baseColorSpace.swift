// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_baseColorSpace(_ r: Recorder) {
    let _: (CGColorSpace) -> CGColorSpace? = { $0.baseColorSpace }
    r.record("compiled", true)
}
