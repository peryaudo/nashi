// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximum_copy_semantics(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    let bound = NSNumber(value: 10)
    f.maximum = bound
    r.record("equal", f.maximum == bound)
    r.record("doubleValue", f.maximum?.doubleValue)
}
