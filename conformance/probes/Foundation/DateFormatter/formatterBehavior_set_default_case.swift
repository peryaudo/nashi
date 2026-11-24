// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_formatterBehavior_set_default_case(_ r: Recorder) {
    let f = DateFormatter()
    f.formatterBehavior = .behavior10_4
    f.formatterBehavior = .default
    r.record("rawValue", f.formatterBehavior.rawValue)
    r.record("isDefaultCase", f.formatterBehavior == .default)
    r.record("is10_4", f.formatterBehavior == .behavior10_4)
}
