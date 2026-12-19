// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_CGContext_drawRadialGradient_startCenter_startRadius_endCenter_endRadius_options(_ r: Recorder) {
    let _: (CGContext) -> (CGGradient, CGPoint, CGFloat, CGPoint, CGFloat, CGGradientDrawingOptions) -> Void = CGContext.drawRadialGradient
    r.record("compiles", true)
}
