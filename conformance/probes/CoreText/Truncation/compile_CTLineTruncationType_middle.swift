// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_compile_CTLineTruncationType_middle(_ r: Recorder) {
    let _: CTLineTruncationType = CTLineTruncationType.middle
    r.record("compiled", true)
}
