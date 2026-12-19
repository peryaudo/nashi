// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_colorTable(_ r: Recorder) {
    let _: (CGColorSpace) -> [UInt8]? = { $0.colorTable }
    r.record("compiled", true)
}
