// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_usesGroupingSeparator_toggle_keeps_size(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.groupingSize = 2
    f.usesGroupingSeparator = false
    f.usesGroupingSeparator = true
    r.record("groupingSize", f.groupingSize)
    r.record("string", f.string(from: 1234567))
}
