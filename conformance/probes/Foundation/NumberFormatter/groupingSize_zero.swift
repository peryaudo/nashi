// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_groupingSize_zero(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.groupingSize = 0
    r.record("readBack", f.groupingSize)
    r.record("usesGroupingSeparator", f.usesGroupingSeparator)
    r.record("string", f.string(from: 1234567.5))
}
