// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximum_set_parses_other_bound(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximum = 100
    r.record("readBack", f.maximum?.doubleValue)
    r.record("inside", f.number(from: "99.5")?.doubleValue)
    r.record("outside", f.number(from: "100.5")?.doubleValue)
}
