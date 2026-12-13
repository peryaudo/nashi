// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_usesGroupingSeparator_style_change(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.usesGroupingSeparator = false
    f.numberStyle = .currency
    r.record("uses", f.usesGroupingSeparator)
    r.record("string", f.string(from: 7654321))
}
