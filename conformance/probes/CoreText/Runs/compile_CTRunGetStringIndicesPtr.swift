// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetStringIndicesPtr(_ r: Recorder) {
    let _: (CTRun) -> UnsafePointer<CFIndex>? = CTRunGetStringIndicesPtr
    r.record("compiled", true)
}
