// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_secondaryGroupingSize_zero_after_set(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.secondaryGroupingSize = 2
    f.secondaryGroupingSize = 0
    r.record("readBack", f.secondaryGroupingSize)
    r.record("string", f.string(from: 61242378.46))
}
