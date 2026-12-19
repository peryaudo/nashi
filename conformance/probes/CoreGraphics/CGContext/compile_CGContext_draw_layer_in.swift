// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_draw_layer_in(_ r: Recorder) {
    let _: (CGContext) -> (CGLayer, CGRect) -> Void = CGContext.draw(_:in:)
    r.record("compiles", true)
}
