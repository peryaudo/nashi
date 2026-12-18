// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.hashValue.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_hashValue(_ r: Recorder) {
    let _: (CGColorSpace) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
