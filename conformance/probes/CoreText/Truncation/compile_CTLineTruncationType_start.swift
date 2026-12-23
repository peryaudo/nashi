// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_compile_CTLineTruncationType_start(_ r: Recorder) {
    let _: CTLineTruncationType = CTLineTruncationType.start
    r.record("compiled", true)
}
