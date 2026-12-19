// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGRect_applying(_ r: Recorder) {
    let _: (CGRect, CGAffineTransform) -> CGRect = { $0.applying($1) }
    r.record("compiled", true)
}
