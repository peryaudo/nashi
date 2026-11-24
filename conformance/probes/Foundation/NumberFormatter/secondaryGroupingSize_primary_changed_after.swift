// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_secondaryGroupingSize_primary_changed_after(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.secondaryGroupingSize = 2
    f.groupingSize = 4
    r.record("secondaryGroupingSize", f.secondaryGroupingSize)
    r.record("string", f.string(from: 1234567890))
}
