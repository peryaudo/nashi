// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRun_equal(_ r: Recorder) {
    let _: (CTRun, CTRun) -> Bool = { $0 == $1 }
    r.record("compiled", true)
}
