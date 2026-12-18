// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.copy().
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_copy(_ r: Recorder) {
    let _: (CGColor) -> CGColor? = { $0.copy() }
    r.record("compiled", true)
}
