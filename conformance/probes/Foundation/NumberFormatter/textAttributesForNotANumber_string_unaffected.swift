// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_textAttributesForNotANumber_string_unaffected(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let before = f.string(from: NSNumber(value: Double.nan))
    f.textAttributesForNotANumber = ["color": "red"]
    r.record("same", f.string(from: NSNumber(value: Double.nan)) == before)
    r.record("string", f.string(from: NSNumber(value: Double.nan)))
}
