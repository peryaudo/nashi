// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_secondaryGroupingSize_hi_IN_set(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "hi_IN")
    f.numberStyle = .decimal
    f.secondaryGroupingSize = 3
    r.record("sizes", [f.groupingSize, f.secondaryGroupingSize])
    r.record("string", f.string(from: 123456789))
}
