// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_secondaryGroupingSize_larger_than_primary(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.groupingSize = 2
    f.secondaryGroupingSize = 4
    r.record("string", f.string(from: 1234567890))
}
