// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.hashValue.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_hashValue(_ r: Recorder) {
    let _: (CGColor) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
