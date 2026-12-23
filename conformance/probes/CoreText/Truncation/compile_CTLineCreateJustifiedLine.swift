// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_Truncation_compile_CTLineCreateJustifiedLine(_ r: Recorder) {
    let _: (CTLine, CGFloat, Double) -> CTLine? = CTLineCreateJustifiedLine
    r.record("compiled", true)
}
