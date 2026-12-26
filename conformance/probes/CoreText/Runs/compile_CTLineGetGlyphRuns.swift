// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTLineGetGlyphRuns(_ r: Recorder) {
    let _: (CTLine) -> CFArray = CTLineGetGlyphRuns
    r.record("compiled", true)
}
