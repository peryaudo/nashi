// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_orientation_from_raw_value(_ r: Recorder) {
    for raw in [UInt32(0), 1, 2, 3, UInt32.max] {
        let value = CTFontOrientation(rawValue: raw)
        r.record("present." + String(raw), value != nil)
        r.record("raw." + String(raw), value?.rawValue)
    }
}
