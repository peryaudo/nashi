// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_translatedBy_x_y(_ r: Recorder) {
    let _: (CGAffineTransform, CGFloat, CGFloat) -> CGAffineTransform = { $0.translatedBy(x: $1, y: $2) }
    r.record("compiled", true)
}
