// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximum_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximum = 10
    f.maximum = nil
    r.record("isNil", f.maximum == nil)
    r.record("outside", f.number(from: "15")?.doubleValue)
}
