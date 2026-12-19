// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransformComponents_init_memberwise(_ r: Recorder) {
    let _: (CGSize, CGFloat, CGFloat, CGVector) -> CGAffineTransformComponents = CGAffineTransformComponents.init(scale:horizontalShear:rotation:translation:)
    r.record("compiled", true)
}
