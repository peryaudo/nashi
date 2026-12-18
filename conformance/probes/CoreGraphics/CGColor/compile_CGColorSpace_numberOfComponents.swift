// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.numberOfComponents.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_numberOfComponents(_ r: Recorder) {
    let _: (CGColorSpace) -> Int = { $0.numberOfComponents }
    r.record("compiled", true)
}
