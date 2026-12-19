// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_copyICCData(_ r: Recorder) {
    let _: (CGColorSpace) -> CFData? = { $0.copyICCData() }
    r.record("compiled", true)
}
