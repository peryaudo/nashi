// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_groupingSize_without_grouping_enabled(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.groupingSize = 3
    r.record("usesGroupingSeparator", f.usesGroupingSeparator)
    r.record("string", f.string(from: 1234567))
}
