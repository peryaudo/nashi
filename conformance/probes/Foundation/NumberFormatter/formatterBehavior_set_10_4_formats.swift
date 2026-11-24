// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formatterBehavior_set_10_4_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.formatterBehavior = .behavior10_4
    f.numberStyle = .decimal
    r.record("is10_4", f.formatterBehavior == .behavior10_4)
    r.record("string", f.string(from: 1234.5))
}
