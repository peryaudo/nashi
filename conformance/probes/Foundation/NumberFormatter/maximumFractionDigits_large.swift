// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumFractionDigits_large(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 340
    r.record("readBack", f.maximumFractionDigits)
    r.record("quarter", f.string(from: 0.25))
    r.record("tenthCount", f.string(from: 0.1)?.count)
}
