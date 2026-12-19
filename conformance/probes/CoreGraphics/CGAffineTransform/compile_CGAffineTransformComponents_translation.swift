// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransformComponents_translation(_ r: Recorder) {
    let _: WritableKeyPath<CGAffineTransformComponents, CGVector> = \CGAffineTransformComponents.translation
    r.record("compiled", true)
}
