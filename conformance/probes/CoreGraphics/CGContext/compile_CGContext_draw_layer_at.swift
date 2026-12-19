// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_draw_layer_at(_ r: Recorder) {
    let _: (CGContext) -> (CGLayer, CGPoint) -> Void = CGContext.draw(_:at:)
    r.record("compiles", true)
}
