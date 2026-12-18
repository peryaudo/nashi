// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.model.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_model(_ r: Recorder) {
    let _: (CGColorSpace) -> CGColorSpaceModel = { $0.model }
    r.record("compiled", true)
}
