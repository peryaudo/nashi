// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_showGlyphs_at(_ r: Recorder) {
    let _: (CGContext) -> ([CGGlyph], [CGPoint]) -> Void = CGContext.showGlyphs(_:at:)
    r.record("compiles", true)
}
