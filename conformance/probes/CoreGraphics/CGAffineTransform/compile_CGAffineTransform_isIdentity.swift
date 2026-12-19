// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_isIdentity(_ r: Recorder) {
    let _: (CGAffineTransform) -> Bool = { $0.isIdentity }
    r.record("compiled", true)
}
