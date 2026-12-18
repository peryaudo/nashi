// SPDX-License-Identifier: Apache-2.0
// Compile probe: CFString.==(_:_:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CFString_equal(_ r: Recorder) {
    let _: (CFString, CFString) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
