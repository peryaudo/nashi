// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Runs_compile_CTRunStatus_rawValue(_ r: Recorder) {
    let _: (CTRunStatus) -> UInt32 = { $0.rawValue }
    r.record("compiled", true)
}
