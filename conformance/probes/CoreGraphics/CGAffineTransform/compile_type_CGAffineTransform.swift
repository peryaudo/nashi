// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_type_CGAffineTransform(_ r: Recorder) {
    let _: CGAffineTransform.Type = CGAffineTransform.self
    r.record("compiled", true)
}
