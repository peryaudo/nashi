// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_CGGradient_init_colorsSpace_colors_locations(_ r: Recorder) {
    let _: (CGColorSpace?, CFArray, UnsafePointer<CGFloat>?) -> CGGradient? = CGGradient.init(colorsSpace:colors:locations:)
    r.record("compiles", true)
}
