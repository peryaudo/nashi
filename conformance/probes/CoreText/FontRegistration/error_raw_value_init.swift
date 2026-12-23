// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_error_raw_value_init(_ r: Recorder) {
    var accepted: [Int] = []
    for raw in -5...1000 {
        if let value = CTFontManagerError(rawValue: raw) {
            accepted.append(value.rawValue == raw ? raw : -1000000)
        }
    }
    r.record("accepted", accepted)
    for raw in [-1, 0, 100, Int.min, Int.max] {
        r.record(String(raw), CTFontManagerError(rawValue: raw)?.rawValue)
    }
}
