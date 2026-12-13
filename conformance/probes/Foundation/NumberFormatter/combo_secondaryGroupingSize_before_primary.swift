// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_secondaryGroupingSize_before_primary(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .decimal
    f.secondaryGroupingSize = 2
    f.groupingSize = 1
    r.record("sizes", [f.groupingSize, f.secondaryGroupingSize])
    r.record("string", f.string(from: 9876543))
}
