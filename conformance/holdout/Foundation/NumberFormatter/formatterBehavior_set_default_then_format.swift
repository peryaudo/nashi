// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formatterBehavior_set_default_then_format(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.formatterBehavior = .default
    r.record("isDefault", f.formatterBehavior == .default)
    r.record("string", f.string(from: 0.75))
}
