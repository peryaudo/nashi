// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_orientation_deprecated_constant_values(_ r: Recorder) {
    let values: [(String, CTFontOrientation)] = [
        ("oldDefault", CTFontOrientation.kCTFontDefaultOrientation),
        ("oldHorizontal", CTFontOrientation.kCTFontHorizontalOrientation),
        ("oldVertical", CTFontOrientation.kCTFontVerticalOrientation),
    ]
    for (label, value) in values {
        r.record(label, value.rawValue)
    }
}
