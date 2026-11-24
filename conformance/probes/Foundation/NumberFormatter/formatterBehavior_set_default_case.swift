// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formatterBehavior_set_default_case(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.formatterBehavior = .default
    r.record("rawValue", f.formatterBehavior.rawValue)
    r.record("isDefault", f.formatterBehavior == .default)
}
