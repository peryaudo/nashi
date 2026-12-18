// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.colorSpace.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_colorSpace(_ r: Recorder) {
    let _: (CGColor) -> CGColorSpace? = { $0.colorSpace }
    r.record("compiled", true)
}
