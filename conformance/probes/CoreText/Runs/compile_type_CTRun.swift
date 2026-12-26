// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_type_CTRun(_ r: Recorder) {
    let _: CTRun.Type = CTRun.self
    r.record("compiled", true)
}
