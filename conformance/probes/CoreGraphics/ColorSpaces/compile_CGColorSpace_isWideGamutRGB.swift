// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_isWideGamutRGB(_ r: Recorder) {
    let _: (CGColorSpace) -> Bool = { $0.isWideGamutRGB }
    r.record("compiled", true)
}
