// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGColor.init(colorSpace:components:).
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_compile_CGColor_init_colorSpace_components(_ r: Recorder) {
    let _: (CGColorSpace, UnsafePointer<CGFloat>) -> CGColor? = CGColor.init(colorSpace:components:)
    r.record("compiled", true)
}
