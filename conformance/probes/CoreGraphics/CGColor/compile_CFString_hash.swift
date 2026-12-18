// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFString.hash(into:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CFString_hash(_ r: Recorder) {
    let _: (CFString, inout Hasher) -> Void = { $0.hash(into: &$1) }
    r.record("compiled", true)
}
