// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_inverted(_ r: Recorder) {
    let _: (CGAffineTransform) -> CGAffineTransform = { $0.inverted() }
    r.record("compiled", true)
}
