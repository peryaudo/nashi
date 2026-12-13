// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_usesGroupingSeparator_true_none_de_DE(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.usesGroupingSeparator = true
    r.record("size", f.groupingSize)
    r.record("string", f.string(from: 1234567.891))
}
