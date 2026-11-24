// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formatWidth_set_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.formatWidth = 10
    f.paddingCharacter = "*"
    r.record("readBack", f.formatWidth)
    r.record("strings", [42.0, -42.0, 1234.5].map { f.string(from: NSNumber(value: $0)) })
}
