// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunStatus_init_rawValue(_ r: Recorder) {
    let _: (UInt32) -> CTRunStatus = CTRunStatus.init(rawValue:)
    r.record("compiled", true)
}
