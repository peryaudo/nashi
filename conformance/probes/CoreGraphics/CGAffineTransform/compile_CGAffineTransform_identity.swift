// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_identity(_ r: Recorder) {
    let _: CGAffineTransform = CGAffineTransform.identity
    r.record("compiled", true)
}
