// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontGetSlantAngle(_ r: Recorder) {
    let _: (CTFont) -> CGFloat = CTFontGetSlantAngle
    r.record("compiled", true)
}
