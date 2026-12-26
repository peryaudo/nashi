// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetStringIndices(_ r: Recorder) {
    let _: (CTRun, CFRange, UnsafeMutablePointer<CFIndex>) -> Void = CTRunGetStringIndices
    r.record("compiled", true)
}
