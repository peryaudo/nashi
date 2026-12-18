// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFString.hashValue.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CFString_hashValue(_ r: Recorder) {
    let _: (CFString) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
