// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.name.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_name(_ r: Recorder) {
    let _: (CGColorSpace) -> CFString? = { $0.name }
    r.record("compiled", true)
}
