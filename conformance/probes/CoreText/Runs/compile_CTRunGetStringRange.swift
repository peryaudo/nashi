// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetStringRange(_ r: Recorder) {
    let _: (CTRun) -> CFRange = CTRunGetStringRange
    r.record("compiled", true)
}
