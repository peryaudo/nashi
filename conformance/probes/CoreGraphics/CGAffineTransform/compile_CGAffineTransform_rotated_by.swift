// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_rotated_by(_ r: Recorder) {
    let _: (CGAffineTransform, CGFloat) -> CGAffineTransform = { $0.rotated(by: $1) }
    r.record("compiled", true)
}
