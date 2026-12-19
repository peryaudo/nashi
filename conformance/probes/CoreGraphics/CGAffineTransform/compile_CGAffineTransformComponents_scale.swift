// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransformComponents_scale(_ r: Recorder) {
    let _: WritableKeyPath<CGAffineTransformComponents, CGSize> = \CGAffineTransformComponents.scale
    r.record("compiled", true)
}
