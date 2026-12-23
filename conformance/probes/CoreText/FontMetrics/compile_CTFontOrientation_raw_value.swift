// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontOrientation_raw_value(_ r: Recorder) {
    let _: (CTFontOrientation) -> UInt32 = { $0.rawValue }
    let _: (UInt32) -> CTFontOrientation? = CTFontOrientation.init(rawValue:)
    r.record("compiled", true)
}
