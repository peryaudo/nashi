// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunStatus_rightToLeft(_ r: Recorder) {
    let _: () -> CTRunStatus = { CTRunStatus.rightToLeft }
    r.record("compiled", true)
}
