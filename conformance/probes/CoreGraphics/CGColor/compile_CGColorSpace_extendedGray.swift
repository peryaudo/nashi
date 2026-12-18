// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.extendedGray.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_extendedGray(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.extendedGray }
    r.record("compiled", true)
}
