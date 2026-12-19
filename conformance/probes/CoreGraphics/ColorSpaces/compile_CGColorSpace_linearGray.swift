// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_linearGray(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.linearGray }
    r.record("compiled", true)
}
