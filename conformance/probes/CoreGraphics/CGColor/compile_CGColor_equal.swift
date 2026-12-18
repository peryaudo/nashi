// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.==(_:_:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_equal(_ r: Recorder) {
    let _: (CGColor, CGColor) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
