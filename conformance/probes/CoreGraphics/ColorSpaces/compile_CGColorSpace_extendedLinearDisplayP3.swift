// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_extendedLinearDisplayP3(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.extendedLinearDisplayP3 }
    r.record("compiled", true)
}
