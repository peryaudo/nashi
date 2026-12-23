// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_compile_CTLineCreateTruncatedLine(_ r: Recorder) {
    let _: (CTLine, Double, CTLineTruncationType, CTLine?) -> CTLine? = CTLineCreateTruncatedLine
    r.record("compiled", true)
}
