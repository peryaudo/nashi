// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGSize_applying(_ r: Recorder) {
    let _: (CGSize, CGAffineTransform) -> CGSize = { $0.applying($1) }
    r.record("compiled", true)
}
