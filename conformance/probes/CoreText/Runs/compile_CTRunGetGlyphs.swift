// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetGlyphs(_ r: Recorder) {
    let _: (CTRun, CFRange, UnsafeMutablePointer<CGGlyph>) -> Void = CTRunGetGlyphs
    r.record("compiled", true)
}
