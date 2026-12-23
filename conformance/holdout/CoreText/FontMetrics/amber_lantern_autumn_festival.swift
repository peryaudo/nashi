// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontMetrics_amber_lantern_autumn_festival(_ r: Recorder) {
    for raw in [UInt32(4), 7, 65536] {
        let value = CTFontOrientation(rawValue: raw)
        r.record("present." + String(raw), value != nil)
        r.record("raw." + String(raw), value?.rawValue)
    }
}
