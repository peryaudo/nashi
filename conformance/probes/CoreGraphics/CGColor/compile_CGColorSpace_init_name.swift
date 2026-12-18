// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.init(name:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_init_name(_ r: Recorder) {
    let _: (CFString) -> CGColorSpace? = CGColorSpace.init(name:)
    r.record("compiled", true)
}
