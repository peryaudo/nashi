// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formatterBehavior_default(_ r: Recorder) {
    let f = NumberFormatter()
    r.record("rawValue", f.formatterBehavior.rawValue)
    r.record("is10_4", f.formatterBehavior == .behavior10_4)
    r.record("isDefault", f.formatterBehavior == .default)
}
