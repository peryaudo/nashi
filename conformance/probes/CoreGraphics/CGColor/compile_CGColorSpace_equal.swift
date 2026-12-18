// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.==(_:_:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_equal(_ r: Recorder) {
    let _: (CGColorSpace, CGColorSpace) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
