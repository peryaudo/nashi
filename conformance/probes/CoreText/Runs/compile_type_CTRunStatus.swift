// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_type_CTRunStatus(_ r: Recorder) {
    let _: CTRunStatus.Type = CTRunStatus.self
    r.record("compiled", true)
}
