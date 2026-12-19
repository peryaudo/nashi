// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_type_CGAffineTransformComponents(_ r: Recorder) {
    let _: CGAffineTransformComponents.Type = CGAffineTransformComponents.self
    r.record("compiled", true)
}
