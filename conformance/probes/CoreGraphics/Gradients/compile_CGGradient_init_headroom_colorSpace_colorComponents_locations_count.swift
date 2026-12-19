// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_CGGradient_init_headroom_colorSpace_colorComponents_locations_count(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let _: (Float, CGColorSpace, UnsafePointer<CGFloat>, UnsafePointer<CGFloat>?, Int) -> CGGradient? = CGGradient.init(headroom:colorSpace:colorComponents:locations:count:)
    }
    r.record("compiles", true)
}
