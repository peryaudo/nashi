// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_generatesDecimalNumbers_precision(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.generatesDecimalNumbers = true
    r.record("text", f.number(from: "12345678901234567890.123456789")?.stringValue)
}
