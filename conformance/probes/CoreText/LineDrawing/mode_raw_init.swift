// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineDrawing_mode_raw_init(_ r: Recorder) {
    for value: Int32 in [-1, 0, 7, 8, 100] {
        r.record("raw" + String(value), CGTextDrawingMode(rawValue: value).map { Int($0.rawValue) })
    }
}
