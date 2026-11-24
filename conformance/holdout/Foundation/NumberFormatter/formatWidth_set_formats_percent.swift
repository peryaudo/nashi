// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formatWidth_set_formats_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.formatWidth = 7
    f.paddingCharacter = "#"
    r.record("readBack", f.formatWidth)
    r.record("strings", [0.5, -0.25, 12.0].map { f.string(from: NSNumber(value: $0)) })
}
