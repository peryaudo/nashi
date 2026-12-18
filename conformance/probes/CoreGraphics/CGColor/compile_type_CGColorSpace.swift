// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColorSpace.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_type_CGColorSpace(_ r: Recorder) {
    let _: CGColorSpace.Type = CGColorSpace.self
    r.record("compiled", true)
}
