// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransformComponents_horizontalShear(_ r: Recorder) {
    let _: WritableKeyPath<CGAffineTransformComponents, CGFloat> = \CGAffineTransformComponents.horizontalShear
    r.record("compiled", true)
}
