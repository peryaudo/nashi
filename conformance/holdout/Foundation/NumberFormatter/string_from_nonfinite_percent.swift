// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_nonfinite_percent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    r.record("nan", f.string(from: NSNumber(value: Double.nan)))
    r.record("positive", f.string(from: NSNumber(value: Double.infinity)))
    r.record("negative", f.string(from: NSNumber(value: -Double.infinity)))
}
