// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_secondaryGroupingSize_cleared_in_hi_IN(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "hi_IN")
    f.numberStyle = .decimal
    f.secondaryGroupingSize = 0
    r.record("readBack", f.secondaryGroupingSize)
    r.record("string", f.string(from: 12345678))
}
