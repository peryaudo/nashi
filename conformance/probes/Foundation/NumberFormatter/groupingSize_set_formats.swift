// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_groupingSize_set_formats(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.groupingSize = 2
    r.record("readBack", f.groupingSize)
    r.record("string", f.string(from: 1234567.5))
}
