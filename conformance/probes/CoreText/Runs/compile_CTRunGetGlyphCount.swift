// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetGlyphCount(_ r: Recorder) {
    let _: (CTRun) -> CFIndex = CTRunGetGlyphCount
    r.record("compiled", true)
}
