// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_CGContext_drawLinearGradient_start_end_options(_ r: Recorder) {
    let _: (CGContext) -> (CGGradient, CGPoint, CGPoint, CGGradientDrawingOptions) -> Void = CGContext.drawLinearGradient
    r.record("compiles", true)
}
