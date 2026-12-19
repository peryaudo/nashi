// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_init_components(_ r: Recorder) {
    let _: (CGAffineTransformComponents) -> CGAffineTransform = CGAffineTransform.init(_:)
    r.record("compiled", true)
}
