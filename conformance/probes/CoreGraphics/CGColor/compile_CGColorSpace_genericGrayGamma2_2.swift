// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.genericGrayGamma2_2.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_genericGrayGamma2_2(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.genericGrayGamma2_2 }
    r.record("compiled", true)
}
