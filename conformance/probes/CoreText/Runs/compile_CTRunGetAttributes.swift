// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetAttributes(_ r: Recorder) {
    let _: (CTRun) -> CFDictionary = CTRunGetAttributes
    r.record("compiled", true)
}
