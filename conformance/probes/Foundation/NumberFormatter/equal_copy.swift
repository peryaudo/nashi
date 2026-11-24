// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_equal_copy(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    let copy = f.copy() as? NumberFormatter
    r.record("equal", copy == f)
    r.record("hashesEqual", copy?.hash == f.hash)
}
