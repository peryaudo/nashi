// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_type_CGGradientDrawingOptions(_ r: Recorder) {
    let _: CGGradientDrawingOptions.Type = CGGradientDrawingOptions.self
    r.record("compiles", true)
}
