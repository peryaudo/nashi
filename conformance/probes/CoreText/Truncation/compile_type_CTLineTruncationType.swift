// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_compile_type_CTLineTruncationType(_ r: Recorder) {
    let _: CTLineTruncationType.Type = CTLineTruncationType.self
    r.record("compiled", true)
}
