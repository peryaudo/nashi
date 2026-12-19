// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransformComponents_init_memberwise(_ r: Recorder) {
    // Both documented initializers are candidates for the four-argument call.
    // Select the defaulted initializer by omitting translation, then bind the
    // remaining writable property to its documented type.
    let _: (CGSize, CGFloat, CGFloat, CGVector) -> CGAffineTransformComponents = { scale, shear, rotation, translation in
        var c = CGAffineTransformComponents(scale: scale, horizontalShear: shear, rotation: rotation)
        c.translation = translation
        return c
    }
    r.record("compiled", true)
}
