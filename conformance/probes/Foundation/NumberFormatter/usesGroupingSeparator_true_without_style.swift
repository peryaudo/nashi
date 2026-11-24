// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesGroupingSeparator_true_without_style(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.usesGroupingSeparator = true
    r.record("groupingSize", f.groupingSize)
    r.record("groupingSeparator", f.groupingSeparator)
    r.record("string", f.string(from: 1234567))
}
