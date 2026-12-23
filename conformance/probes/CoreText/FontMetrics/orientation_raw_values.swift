// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_orientation_raw_values(_ r: Recorder) {
    let values: [(String, CTFontOrientation)] = [
        ("default", .default),
        ("horizontal", .horizontal),
        ("vertical", .vertical),
    ]
    for (label, value) in values {
        r.record(label, value.rawValue)
    }
    r.record("defaultEqualsHorizontal", CTFontOrientation.default == .horizontal)
}
