// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_CGGradientDrawingOptions_init_rawValue(_ r: Recorder) {
    let _: (UInt32) -> CGGradientDrawingOptions = CGGradientDrawingOptions.init(rawValue:)
    r.record("compiles", true)
}
