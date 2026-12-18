// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.sRGB.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_sRGB(_ r: Recorder) {
    let _: () -> CFString = { CGColorSpace.sRGB }
    r.record("compiled", true)
}
