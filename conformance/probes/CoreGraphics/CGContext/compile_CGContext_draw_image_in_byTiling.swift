// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_draw_image_in_byTiling(_ r: Recorder) {
    let _: (CGContext) -> (CGImage, CGRect, Bool) -> Void = CGContext.draw(_:in:byTiling:)
    let _: (CGContext, CGImage, CGRect) -> Void = { context, image, rect in
        context.draw(image, in: rect)
    }
    r.record("compiles", true)
}
