// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_type_UniChar(_ r: Recorder) {
    let _: UniChar.Type = UInt16.self
    r.record("compiled", true)
}
