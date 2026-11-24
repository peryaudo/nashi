// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_equal_other_class(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("number", f.isEqual(NSNumber(value: 1)))
    r.record("nil", f.isEqual(nil))
}
