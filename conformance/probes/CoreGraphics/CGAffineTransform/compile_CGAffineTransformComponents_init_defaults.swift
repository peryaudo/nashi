// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransformComponents_init_defaults(_ r: Recorder) {
    let _: CGAffineTransformComponents = CGAffineTransformComponents(scale: CGSize(width: 2, height: 3))
    r.record("compiled", true)
}
