// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.alpha.
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_alpha(_ r: Recorder) {
    let _: (CGColor) -> CGFloat = { $0.alpha }
    r.record("compiled", true)
}
