// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontGetUnderlinePosition(_ r: Recorder) {
    let _: (CTFont) -> CGFloat = CTFontGetUnderlinePosition
    r.record("compiled", true)
}
