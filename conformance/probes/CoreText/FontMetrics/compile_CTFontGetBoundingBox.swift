// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontGetBoundingBox(_ r: Recorder) {
    let _: (CTFont) -> CGRect = CTFontGetBoundingBox
    r.record("compiled", true)
}
