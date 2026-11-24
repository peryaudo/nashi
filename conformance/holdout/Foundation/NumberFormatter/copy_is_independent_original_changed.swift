// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_copy_is_independent_original_changed(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let copy = f.copy() as? NumberFormatter
    f.numberStyle = .percent
    f.decimalSeparator = ";"
    r.record("original", f.string(from: 0.5))
    r.record("copy", copy?.string(from: 0.5))
}
