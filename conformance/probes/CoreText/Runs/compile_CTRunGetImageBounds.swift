// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetImageBounds(_ r: Recorder) {
    let _: (CTRun, CGContext?, CFRange) -> CGRect = CTRunGetImageBounds
    r.record("compiled", true)
}
