// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_decomposed(_ r: Recorder) {
    let _: (CGAffineTransform) -> CGAffineTransformComponents = { $0.decomposed() }
    r.record("compiled", true)
}
