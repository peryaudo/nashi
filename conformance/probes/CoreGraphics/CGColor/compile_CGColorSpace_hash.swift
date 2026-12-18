// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.hash(into:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColorSpace_hash(_ r: Recorder) {
    let _: (CGColorSpace, inout Hasher) -> Void = { $0.hash(into: &$1) }
    r.record("compiled", true)
}
