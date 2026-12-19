// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_CGGradient_init_colorSpace_colorComponents_locations_count(_ r: Recorder) {
    let _: (CGColorSpace, UnsafePointer<CGFloat>, UnsafePointer<CGFloat>?, Int) -> CGGradient? = CGGradient.init(colorSpace:colorComponents:locations:count:)
    r.record("compiles", true)
}
