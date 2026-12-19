// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_CGGradientDrawingOptions_drawsBeforeStartLocation(_ r: Recorder) {
    let _: CGGradientDrawingOptions = .drawsBeforeStartLocation
    r.record("compiles", true)
}
