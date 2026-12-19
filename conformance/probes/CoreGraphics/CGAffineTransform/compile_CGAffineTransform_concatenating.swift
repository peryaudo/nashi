// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_concatenating(_ r: Recorder) {
    let _: (CGAffineTransform, CGAffineTransform) -> CGAffineTransform = { $0.concatenating($1) }
    r.record("compiled", true)
}
