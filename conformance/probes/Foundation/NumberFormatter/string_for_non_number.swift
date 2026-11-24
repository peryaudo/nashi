// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_for_non_number(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("string", f.string(for: "1234.5"))
    r.record("date", f.string(for: Date(timeIntervalSinceReferenceDate: 0)))
}
