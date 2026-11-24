// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimum_set_parses(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimum = 10
    r.record("readBack", f.minimum?.doubleValue)
    r.record("inside", f.number(from: "15")?.doubleValue)
    r.record("outside", f.number(from: "5")?.doubleValue)
}
