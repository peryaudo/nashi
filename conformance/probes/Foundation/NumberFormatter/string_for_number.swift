// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_for_number(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("number", f.string(for: NSNumber(value: 1234.5)))
    r.record("double", f.string(for: 1234.5))
    r.record("int", f.string(for: 42))
}
