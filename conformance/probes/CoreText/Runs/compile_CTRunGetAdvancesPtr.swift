// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunGetAdvancesPtr(_ r: Recorder) {
    let _: (CTRun) -> UnsafePointer<CGSize>? = CTRunGetAdvancesPtr
    r.record("compiled", true)
}
