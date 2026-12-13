// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_string_from_unconfigured_negative_large(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    r.record("strings", [-0.5, -1.5, 1234567.0, 0.1234].map { f.string(from: NSNumber(value: $0)) })
}
