// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_setShouldSubpixelPositionFonts(_ r: Recorder) {
    let _: (CGContext) -> (Bool) -> Void = CGContext.setShouldSubpixelPositionFonts(_:)
    r.record("compiles", true)
}
