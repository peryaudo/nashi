// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_setFillColor_cmyk(_ r: Recorder) {
    let _: (CGContext) -> (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat) -> Void = CGContext.setFillColor(cyan:magenta:yellow:black:alpha:)
    r.record("compiles", true)
}
