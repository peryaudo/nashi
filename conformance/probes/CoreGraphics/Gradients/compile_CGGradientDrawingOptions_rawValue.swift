// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_CGGradientDrawingOptions_rawValue(_ r: Recorder) {
    let _: KeyPath<CGGradientDrawingOptions, UInt32> = \CGGradientDrawingOptions.rawValue
    r.record("compiles", true)
}
