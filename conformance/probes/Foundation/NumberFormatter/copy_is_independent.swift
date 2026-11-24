// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_copy_is_independent(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let copy = f.copy() as? NumberFormatter
    copy?.maximumFractionDigits = 0
    copy?.groupingSeparator = "_"
    r.record("distinctObject", copy !== f)
    r.record("original", f.string(from: 1234.5))
    r.record("copy", copy?.string(from: 1234.5))
}
