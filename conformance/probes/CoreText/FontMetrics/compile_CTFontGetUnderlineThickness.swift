// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontGetUnderlineThickness(_ r: Recorder) {
    let _: (CTFont) -> CGFloat = CTFontGetUnderlineThickness
    r.record("compiled", true)
}
