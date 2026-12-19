// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_linearDisplayP3(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.linearDisplayP3 }
    r.record("compiled", true)
}
