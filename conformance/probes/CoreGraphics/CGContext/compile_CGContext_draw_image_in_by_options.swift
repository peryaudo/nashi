// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_draw_image_in_by_options(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, *) {
        let _: (CGContext) -> (CGImage, CGRect, CGToneMapping, CFDictionary?) -> Bool = CGContext.draw(_:in:by:options:)
        let _: (CGContext, CGImage, CGRect) -> Bool = { context, image, rect in
            context.draw(image, in: rect, options: nil)
        }
    }
    r.record("compiles", true)
}
