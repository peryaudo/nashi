// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimum_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimum = 10
    f.minimum = nil
    r.record("isNil", f.minimum == nil)
    r.record("outside", f.number(from: "5")?.doubleValue)
}
