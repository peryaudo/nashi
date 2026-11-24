// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_for_decimal_value(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("decimal", f.string(for: Decimal(string: "9876.25")))
    r.record("array", f.string(for: [1, 2]))
}
