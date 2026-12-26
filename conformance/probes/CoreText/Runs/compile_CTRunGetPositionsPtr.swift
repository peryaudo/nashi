// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetPositionsPtr(_ r: Recorder) {
    let _: (CTRun) -> UnsafePointer<CGPoint>? = CTRunGetPositionsPtr
    r.record("compiled", true)
}
