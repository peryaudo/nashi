// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.extendedSRGB.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_extendedSRGB(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.extendedSRGB }
    r.record("compiled", true)
}
