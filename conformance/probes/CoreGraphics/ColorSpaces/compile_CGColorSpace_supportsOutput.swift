// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_supportsOutput(_ r: Recorder) {
    let _: (CGColorSpace) -> Bool = { $0.supportsOutput }
    r.record("compiled", true)
}
