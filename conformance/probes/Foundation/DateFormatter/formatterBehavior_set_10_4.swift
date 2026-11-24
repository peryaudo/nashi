// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_formatterBehavior_set_10_4(_ r: Recorder) {
    let f = DateFormatter()
    f.formatterBehavior = .behavior10_4
    r.record("rawValue", f.formatterBehavior.rawValue)
    r.record("is10_4", f.formatterBehavior == .behavior10_4)
}
