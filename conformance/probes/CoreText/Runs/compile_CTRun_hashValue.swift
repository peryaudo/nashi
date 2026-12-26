// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRun_hashValue(_ r: Recorder) {
    let _: (CTRun) -> Int = { $0.hashValue }
    r.record("compiled", true)
}
