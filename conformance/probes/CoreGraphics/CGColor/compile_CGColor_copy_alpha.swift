// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.copy(alpha:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_copy_alpha(_ r: Recorder) {
    let _: (CGColor, CGFloat) -> CGColor? = { $0.copy(alpha: $1) }
    r.record("compiled", true)
}
