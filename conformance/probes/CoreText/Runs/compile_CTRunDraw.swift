// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunDraw(_ r: Recorder) {
    let _: (CTRun, CGContext, CFRange) -> Void = CTRunDraw
    r.record("compiled", true)
}
