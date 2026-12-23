// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_compile_CTLineTruncationType_init_rawValue(_ r: Recorder) {
    let _: (UInt32) -> CTLineTruncationType? = CTLineTruncationType.init(rawValue:)
    r.record("compiled", true)
}
