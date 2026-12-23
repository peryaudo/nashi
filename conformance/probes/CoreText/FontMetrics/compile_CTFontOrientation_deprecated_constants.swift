// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_compile_CTFontOrientation_deprecated_constants(_ r: Recorder) {
    let _: [CTFontOrientation] = [
        CTFontOrientation.kCTFontDefaultOrientation,
        CTFontOrientation.kCTFontHorizontalOrientation,
        CTFontOrientation.kCTFontVerticalOrientation,
    ]
    r.record("compiled", true)
}
